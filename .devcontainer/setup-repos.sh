mkdir -p /home/vscode/.nuget
echo "$NUGET_CONTAINERS_CONFIG_BASE64" | base64 -d > /home/vscode/.nuget/nuget.containers.config
echo 'export Parameters__nuget-config-path="/home/vscode/.nuget/nuget.containers.config"' >> ~/.bashrc
