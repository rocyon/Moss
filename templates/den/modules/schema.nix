{ den, moss, ... }:
{
  den.schema.host.options = {
    settings = moss.denful.settingsOption { root = den.aspects; };
  };

  den.schema.host.includes = [
    (moss.denful.batteries.autoInclude { root = den.aspects; })
  ];
}
