# SSM without VPC Endpoint

## Install ssm plugin on Mac
Please refer to AWS documentation [here](https://docs.aws.amazon.com/systems-manager/latest/userguide/install-plugin-macos-overview.html).

1. Download the latest version of the Session Manager plugin for macOS (ARM64) using the following command:
```bash
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/mac_arm64/session-manager-plugin.pkg" -o "session-manager-plugin.pkg"
```

2. Install the downloaded package using the following command:
```bash
sudo installer -pkg session-manager-plugin.pkg -target /
sudo ln -s /usr/local/sessionmanagerplugin/bin/session-manager-plugin /usr/local/bin/session-manager-plugin
```


3. Verify the installation by running the following command:
```bash
aws ssm start-session --target <instance-id> --region ${var.aws_region}
```
