#: -----------------------------------------------------------------------------
#: [hapix -> modules -> devenv -> schema]
#: -----------------------------------------------------------------------------
{yen, ...}: {
  yen.kinds.root.sinks.devenv = {
    reduce = yen.reduce.modules;
    allowOrphan = true;
  };
}
