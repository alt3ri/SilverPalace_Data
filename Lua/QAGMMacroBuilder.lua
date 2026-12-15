local Commands = require("Module/CommonSubModule/SubModule_QAGM/QAGMCommandMacroBuilder")
local Builder = {}

function Builder.Build(registry, ownerId, mode, commands, state, options)
  options = options or {}
  local context = {}
  for key, value in pairs(options.Context or {}) do
    context[key] = value
  end
  context.InternalProjection = true
  return Commands.RegisterTab({
    Registry = registry,
    OwnerId = ownerId,
    GmKey = options.GmKey or "qagm/" .. ("compact" == mode and "compact" or "maximized"),
    CategoryKey = options.CategoryKey,
    CategoryName = options.CategoryName,
    TabKey = options.TabKey,
    TabName = options.TabName,
    Commands = commands,
    State = state,
    Context = context,
    Mode = mode,
    Style = options.Style,
    SearchQuery = options.SearchQuery,
    SearchPage = options.SearchPage,
    SearchPageCount = options.SearchPageCount,
    CardWidth = options.CardWidth,
    PageHeight = "compact" == mode and options.PageHeight or nil,
    Yield = options.Yield
  })
end

return Builder
