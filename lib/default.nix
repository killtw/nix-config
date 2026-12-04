# Custom library functions
{ lib, ... }:

let
  # Import Home Manager specific functions
  homeLib = import ./home.nix { inherit lib; };
in

# Merge all library functions
homeLib // {
  # Generic utility function to create options with custom types
  mkOpt = type: default: description:
    lib.mkOption {
      inherit type default description;
    };

  # Utility function to create boolean options with default values
  mkBoolOpt = default: description:
    lib.mkOption {
      type = lib.types.bool;
      inherit default description;
    };

  # Utility function to create string options with default values
  mkStrOpt = default: description:
    lib.mkOption {
      type = lib.types.str;
      inherit default description;
    };

  # Utility function to create nullable string options
  mkStrOptNull = description:
    lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      inherit description;
    };

  # Utility function to create list options with default values
  mkListOpt = elementType: default: description:
    lib.mkOption {
      type = lib.types.listOf elementType;
      inherit default description;
    };

  # Utility function to create attribute set options with default values
  mkAttrsOpt = default: description:
    lib.mkOption {
      type = lib.types.attrs;
      inherit default description;
    };

  # Utility function to create enum options
  mkEnumOpt = values: default: description:
    lib.mkOption {
      type = lib.types.enum values;
      inherit default description;
    };

  # Package management helpers
  mkPackageWithFallback = cfg: defaultPkg:
    if cfg.package != null then cfg.package else defaultPkg;

  # Conditional package inclusion
  mkConditionalPackages = condition: packages:
    if condition then packages else [];

  mkDarwinSuiteOptions = homeLib.mkSuiteOptions;
}
