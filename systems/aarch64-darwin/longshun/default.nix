{ namespace, ... }: {
  ${namespace} = {
    suites = {
      ai.enable = true;
      common.enable = true;
      communication.enable = true;
      development.enable = true;
      gaming.enable = false;
      media.enable = true;
      printing.enable = false;
      system.enable = true;
    };

    user.hostname = "longshun";
  };
}
