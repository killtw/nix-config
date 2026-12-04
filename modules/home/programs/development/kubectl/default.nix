# Kubectl Kubernetes CLI module with namespace support
{ lib, pkgs, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.programs.development.kubectl;
in
{
  options.${namespace}.programs.development.kubectl = mkDevelopmentToolOptions "Kubectl" // {
    # Kubectl-specific options
    enableKubectx = mkBoolOpt true "Enable kubectx for context switching";
    enableKubens = mkBoolOpt true "Enable kubens for namespace switching";

    plugins = mkListOpt types.package [] "Kubectl plugins to install";

    kubeconfig = mkStrOptNull "Path to kubeconfig file";
  };

  config = mkIf cfg.enable {
    # Kubectl packages and plugins
    home.packages = [
      (mkPackageWithFallback cfg pkgs.kubectl)
    ] ++ cfg.plugins
      ++ mkConditionalPackages cfg.enableKubectx [ pkgs.kubectx ]
      ++ mkConditionalPackages cfg.enableKubens [ pkgs.kubectx ]  # kubens is part of kubectx package
      ++ (with pkgs; [
        # YAML processing tools
        yq
        # JSON processing
        jq
      ]);

    # Environment variables
    home.sessionVariables = {
      KUBE_EDITOR = "vim";
      KUBECTL_EXTERNAL_DIFF = "diff";
    } // (optionalAttrs (cfg.kubeconfig != null) {
      KUBECONFIG = cfg.kubeconfig;
    });
  };
}
