{ namespace, ... }: {
  ${namespace} = {
    suites = {
      ai.enable = true;
      common.enable = true;
      communication.enable = true;
      development.enable = true;
      gaming.enable = true;
      media.enable = true;
      printing.enable = true;
      system.enable = true;
    };

    user.hostname = "m4";
  };
}
