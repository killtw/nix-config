{ namespace, ... }: {
  ${namespace} = {
    suites = {
      common.enable = true;
      communication.enable = true;
      development = {
        enable = true;
        extraBrews = [ "pi-coding-agent" ];
      };
      gaming.enable = true;
      media.enable = true;
      printing.enable = true;
      system.enable = true;
    };

    user.hostname = "m4";
  };
}
