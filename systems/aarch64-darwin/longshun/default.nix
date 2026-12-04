{ namespace, ... }: {
  ${namespace} = {
    suites = {
      common.enable = true;
      communication.enable = true;
      development.enable = true;
      media.enable = true;
      system.enable = true;
    };

    user.hostname = "longshun";
  };
}
