local BoardNodeHandlerBase = {}

function BoardNodeHandlerBase.New(owner)
  return setmetatable({owner = owner}, {__index = BoardNodeHandlerBase})
end

return BoardNodeHandlerBase
