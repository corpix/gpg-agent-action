# gpg agent action

This Action sets up a GPG and SSH agent. It imports a GPG private key and configures the agent for use with SSH.

## Inputs

| Name | Description | Required |
|------|-------------|----------|
| `gpg-private-key` | The GPG private key | Yes |
| `gpg-passphrase` | The passphrase for the GPG private key | Yes |

## Usage

To use this action in your workflow, add the following step:

```yaml
- name: Set up GPG and SSH Agent
  uses: https://git.tatikoma.dev/corpix/gpg-agent-action@master
  with:
    gpg-private-key: ${{ secrets.GPG_PRIVATE_KEY }}
    gpg-passphrase: ${{ secrets.GPG_PASSPHRASE }}
```

Make sure to set the `GPG_PRIVATE_KEY` and `GPG_PASSPHRASE` secrets in your repository settings.

## What it does

The action runs a bash script (`action.sh`) that:

1. Creates a custom pinentry script to handle passphrase input.
2. Sets up GPG configuration files.
3. Starts the GPG agent.
4. Imports the provided GPG private key.
5. Configures the GPG key for SSH use.

## File Structure

```
gpg-agent-action/
├── action.yml
├── action.sh
└── readme.md
```

## Customization

To modify the GPG and SSH setup process, edit the `action.sh` file. This makes it easier to maintain and update the script as needed.

## Security

This action handles sensitive information. Make sure to:

- Use GitHub Secrets to store your GPG private key and passphrase.
- Review the action's code to ensure it meets your security requirements.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
