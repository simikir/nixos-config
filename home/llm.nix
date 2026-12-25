{ config, pkgs, ...}:

{
  programs.opencode = {
    enable = true;

    settings = {
      providers.kit = {
        name = "KIT KI-Toolbox";
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "https://ki-toolbox.scc.kit.edu/api";
          apiKey = "{file:~/.config/opencode/kit-ki-toolbox-api-key}";
        };
        models = {
          "kit.glm-5.3-flash" = {
            name = "GLM 5.3 Flash";
          };
          "kit.deepseek-v4.1-flash" = {
            name = "DeepSeek V4.1 Flash";
          };
        };
      };

      model = "kit/kit.deepseek-v4.1-flash";

      shell = "/usr/bin/env bash";

      permissions = [
        { action = "edit"; resource = "*"; effect = "ask"; }
        { action = "external_directory"; resource = "*"; effect = "ask"; }

        { action = "shell"; resource = "*"; effect = "ask"; }
      ];

    };
  };
}
