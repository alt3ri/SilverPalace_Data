local Visuals = {}
local TextureRoot = "/Game/UI/Common/Atlas/Icon/Fireworks/Fire_Icon_State/"
local SpriteRoot = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_BigWorld/BW_Fireworks/Icon/"

local function path(Root, Name)
  return Root .. Name .. "." .. Name
end

local function pair(Root, Stem, Index, Name)
  return {
    Name = Name,
    Inactive = path(Root, Stem .. "_InActive_" .. Index),
    Active = path(Root, Stem .. "_Active_" .. Index)
  }
end

local Builtin = {}
local Colors = {
  {"Purple", "\231\180\171\232\137\178"},
  {"Blue", "\232\147\157\232\137\178"},
  {"Cyan", "\233\157\146\232\137\178"},
  {"Green", "\231\187\191\232\137\178"},
  {
    "YellowGreen",
    "\233\187\132\231\187\191\232\137\178"
  },
  {"Yellow", "\233\187\132\232\137\178"},
  {"Orange", "\230\169\153\232\137\178"},
  {"Red", "\231\186\162\232\137\178"}
}
for Index, Color in ipairs(Colors) do
  Builtin["Color." .. Color[1]] = pair(TextureRoot, "T_Fireworks_Style1", string.format("%02d", Index), Color[2])
end
for Index = 1, 12 do
  local Id = string.format("%02d", Index)
  Builtin["Shape." .. Id] = pair(TextureRoot, "T_Fireworks_Style3", Id, "\231\131\159\232\138\177\229\189\162\231\138\182 " .. Id)
end
Builtin["Operation.Mixed"] = pair(SpriteRoot, "T_Fireworks_Style2", "01", "\230\183\183\229\144\136\230\147\141\228\189\156")

local function validPath(Value)
  return type(Value) == "string" and Value:match("^/Game/[%w_/]+%.[%w_]+$") ~= nil
end

local function copy(Value)
  if type(Value) ~= "table" then
    return Value
  end
  local Result = {}
  for K, V in pairs(Value) do
    Result[K] = copy(V)
  end
  return Result
end

function Visuals.Build(Config)
  local Overrides = Config.Presentation and Config.Presentation.StyleVisuals
  if nil ~= Overrides and type(Overrides) ~= "table" then
    return nil, {
      Code = "StyleVisuals"
    }
  end
  for Id, Value in pairs(Overrides or {}) do
    if not (type(Id) == "string" and Id:find("%S") and type(Value) == "table" and "string" == type(Value.Name) and Value.Name:find("%S") and validPath(Value.Inactive)) or not validPath(Value.Active) then
      return nil, {
        Code = "StyleVisuals",
        Details = Id
      }
    end
  end
  local Result = {}
  for _, Cell in ipairs(Config.Cells) do
    if Cell.StyleId and not Result[Cell.StyleId] then
      Result[Cell.StyleId] = copy((Overrides or {})[Cell.StyleId] or Builtin[Cell.StyleId] or {
        Name = Cell.StyleId,
        Missing = true
      })
    end
  end
  return Result
end

return Visuals
