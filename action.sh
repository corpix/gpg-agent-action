#!/bin/bash

cat <<'EOF' > ~/pinentry
#!/bin/bash
escape() {
    local input="$1"
    local output=""
    local i
    for (( i=0; i<${#input}; i++ )); do
        char="${input:i:1}"
        case "$char" in
            $'\r') output+='%0D' ;;
            $'\n') output+='%0A' ;;
            '%')   output+='%25' ;;
            $'\\') output+='%5C' ;;
            *)     output+="$char" ;;
        esac
    done

    echo "$output"
}
echo "OK"
while IFS='\n' read -r line; do
    case "$line" in
        GETPIN)
            echo "D $(escape "$GPG_PASSPHRASE")"
            echo "OK"
            ;;
        BYE)
            echo "OK"
            exit 0
            ;;
        *)
            echo "OK"
            ;;
    esac
done
EOF
chmod 755 ~/pinentry
mkdir -p ~/.gnupg
chmod 700 ~/.gnupg
cat <<EOF > ~/.gnupg/gpg.conf
use-agent
EOF
cat <<EOF > ~/.gnupg/gpg-agent.conf
#verbose
#debug-level guru
log-file /dev/stderr
enable-ssh-support
pinentry-program ~/pinentry
EOF
gpg-agent --daemon
echo -e "$GPG_PRIVATE_KEY" | gpg --batch --yes --passphrase-fd 3 --import 3<<<"$GPG_PASSPHRASE"
gpg --list-secret-keys --keyid-format=long
export KEY_ID=$(gpg --list-secret-keys --keyid-format LONG | grep sec | cut -d '/' -f 2 | cut -d ' ' -f 1)
echo -e "5\ny\n" | gpg --batch --yes --no-tty --command-fd 0 --expert --edit-key $KEY_ID trust
export GPG_TTY=$(tty)
export SSH_AUTH_SOCK=$(gpgconf --list-dirs agent-ssh-socket)
gpg --export-ssh-key $KEY_ID
export KEY_GRIP=$(gpg --with-keygrip --with-subkey-fingerprint --list-secret-keys $KEY_ID | awk '/ssb.*[A]/{getline;getline;print $3}')
echo $KEY_GRIP > ~/.gnupg/sshcontrol
gpg-connect-agent killagent /bye
gpg-agent --daemon

eval "$ACTION_COMMAND"
