local c_UMG_FireWorksViewTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/ControllerBase/c_UMG_FireWorksViewTest_Main_Base")
local LOG_PREFIX = "[FireWorksViewTest]"
local CURSOR_OWNER = "FireWorksViewTest"
local PuzzleRules = require("Util/UIUtil/FireWorksPuzzleRules")
local PuzzleHint = require("Util/UIUtil/FireWorksPuzzleHint")
local PuzzleVisuals = require("Util/UIUtil/FireWorksPuzzleVisuals")
local CONNECTION_STYLE = 101
local HINT_CONNECTION_STYLE = 102
local VIEW_MAX_ZOOM = 1.0
local VIEW_MIN_ZOOM_RATIO = 0.7
local VIEW_WHEEL_ZOOM_SPEED = 0.12
local STATE_EDITING = "Editing"
local STATE_COMPLETED = "Completed"
local TYPE_START = "Start"
local TYPE_END = "End"
local TYPE_COLOR = "Color"
local TYPE_OPERATION = "Operation"
local TYPE_SHAPE = "Shape"
local TYPE_BLOCKED = "Blocked"
local TYPE_REWARD = "Reward"
local TYPE_COST = "Cost"
local TYPE_DIRECTION = "Direction"
local TYPE_PORTAL_IN = "PortalIn"
local TYPE_PORTAL_OUT = "PortalOut"
local TYPE_KEY = "Key"
local TYPE_LOCK = "Lock"
local STYLE_START = 2001
local STYLE_END = 2002
local STYLE_COLOR = 2003
local STYLE_OPERATION = 2004
local STYLE_SHAPE = 2005
local STYLE_BLOCKED = 2006
local STYLE_REWARD = 2007
local STYLE_COST = 2008
local STYLE_DIRECTION = 2009
local STYLE_PORTAL_IN = 2010
local STYLE_PORTAL_OUT = 2011
local STYLE_KEY = 2012
local STYLE_LOCK = 2013
local ICON_ROOT = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_Fireworks/Fireworks_Icon/"
local FOCUS_CLASS = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_FireWorksViewTest/" .. "UMG_FireWorksFocus_Test.UMG_FireWorksFocus_Test_C"
local STYLE_CONFIG = {
  [TYPE_START] = {
    ID = STYLE_START,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Start.UMG_Fireworks_Icon_Start_C"
  },
  [TYPE_END] = {
    ID = STYLE_END,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_End.UMG_Fireworks_Icon_End_C"
  },
  [TYPE_COLOR] = {
    ID = STYLE_COLOR,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Style1.UMG_Fireworks_Icon_Style1_C"
  },
  [TYPE_OPERATION] = {
    ID = STYLE_OPERATION,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Style2.UMG_Fireworks_Icon_Style2_C"
  },
  [TYPE_SHAPE] = {
    ID = STYLE_SHAPE,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Style3.UMG_Fireworks_Icon_Style3_C"
  },
  [TYPE_BLOCKED] = {
    ID = STYLE_BLOCKED,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_BlockedArea.UMG_Fireworks_Icon_BlockedArea_C"
  },
  [TYPE_REWARD] = {
    ID = STYLE_REWARD,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Reward.UMG_Fireworks_Icon_Reward_C"
  },
  [TYPE_COST] = {
    ID = STYLE_COST,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Cost.UMG_Fireworks_Icon_Cost_C"
  },
  [TYPE_DIRECTION] = {
    ID = STYLE_DIRECTION,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Direction.UMG_Fireworks_Icon_Direction_C"
  },
  [TYPE_PORTAL_IN] = {
    ID = STYLE_PORTAL_IN,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_In.UMG_Fireworks_Icon_In_C"
  },
  [TYPE_PORTAL_OUT] = {
    ID = STYLE_PORTAL_OUT,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Out.UMG_Fireworks_Icon_Out_C"
  },
  [TYPE_KEY] = {
    ID = STYLE_KEY,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Key.UMG_Fireworks_Icon_Key_C"
  },
  [TYPE_LOCK] = {
    ID = STYLE_LOCK,
    Class = ICON_ROOT .. "UMG_Fireworks_Icon_Lock.UMG_Fireworks_Icon_Lock_C"
  }
}
local POINTS = {
  {
    X = 0,
    Y = 9,
    Type = TYPE_START,
    Name = "\232\181\183\231\130\185",
    Desc = "\230\175\143\229\177\128\229\148\175\228\184\128\227\128\130\233\166\150\230\172\161\232\191\158\231\186\191\229\191\133\233\161\187\228\187\142\232\191\153\233\135\140\229\188\128\229\167\139\227\128\130"
  },
  {
    X = 9,
    Y = 0,
    Type = TYPE_END,
    Name = "\231\187\136\231\130\185",
    Desc = "\230\138\181\232\190\190\231\187\136\231\130\185\229\185\182\230\187\161\232\182\179\229\133\168\233\131\168\230\160\183\229\188\143\228\184\142\231\137\185\230\174\138\232\166\129\230\177\130\229\144\142\239\188\140\230\137\141\229\143\175\229\174\140\230\136\144\229\136\182\228\189\156\227\128\130"
  },
  {
    X = 2,
    Y = 7,
    Type = TYPE_COLOR,
    StyleId = "Color.Red",
    Name = "\231\186\162\232\137\178\230\160\183\229\188\143\231\130\185",
    Desc = "\233\162\156\232\137\178\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\227\128\130\230\156\172\229\133\179\232\166\129\230\177\130\231\172\172\228\184\128\228\184\170\231\187\143\232\191\135\231\154\132\230\160\183\229\188\143\231\130\185\229\191\133\233\161\187\230\152\175\231\186\162\232\137\178\227\128\130"
  },
  {
    X = 1,
    Y = 7,
    Type = TYPE_SHAPE,
    Name = "\229\189\162\231\138\182\230\160\183\229\188\143\231\130\185",
    Desc = "\229\189\162\231\138\182\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 0,
    Y = 7,
    Type = TYPE_OPERATION,
    Name = "\230\147\141\228\189\156\230\160\183\229\188\143\231\130\185",
    Desc = "\230\147\141\228\189\156\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\227\128\130\230\156\172\229\133\179\232\166\129\230\177\130\230\156\128\229\144\142\231\187\143\232\191\135\231\154\132\230\160\183\229\188\143\231\130\185\228\184\186\230\147\141\228\189\156\231\130\185\227\128\130"
  },
  {
    X = 1,
    Y = 6,
    Type = TYPE_COLOR,
    StyleId = "Color.Yellow",
    Name = "\233\187\132\232\137\178\230\160\183\229\188\143\231\130\185",
    Desc = "\233\162\156\232\137\178\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 4,
    Y = 6,
    Type = TYPE_SHAPE,
    Name = "\229\189\162\231\138\182\230\160\183\229\188\143\231\130\185",
    Desc = "\229\189\162\231\138\182\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 5,
    Y = 6,
    Type = TYPE_OPERATION,
    Name = "\230\147\141\228\189\156\230\160\183\229\188\143\231\130\185",
    Desc = "\230\147\141\228\189\156\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 5,
    Y = 4,
    Type = TYPE_COLOR,
    StyleId = "Color.Blue",
    Name = "\232\147\157\232\137\178\230\160\183\229\188\143\231\130\185",
    Desc = "\233\162\156\232\137\178\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 6,
    Y = 4,
    Type = TYPE_SHAPE,
    Name = "\229\189\162\231\138\182\230\160\183\229\188\143\231\130\185",
    Desc = "\229\189\162\231\138\182\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 7,
    Y = 4,
    Type = TYPE_OPERATION,
    Name = "\230\147\141\228\189\156\230\160\183\229\188\143\231\130\185",
    Desc = "\230\147\141\228\189\156\231\177\187\231\131\159\232\138\177\230\160\183\229\188\143\239\188\140\231\187\143\232\191\135\229\144\142\232\174\161\229\133\165\230\160\183\229\188\143\232\191\155\229\186\166\227\128\130"
  },
  {
    X = 5,
    Y = 1,
    Type = TYPE_OPERATION,
    Name = "\230\156\128\231\187\136\230\147\141\228\189\156\231\130\185",
    Desc = "\229\174\140\230\149\180\232\183\175\231\186\191\228\184\173\231\154\132\230\156\128\229\144\142\228\184\128\228\184\170\230\160\183\229\188\143\231\130\185\239\188\140\231\148\168\228\186\142\230\187\161\232\182\179\226\128\156\230\156\128\229\144\142\231\187\143\232\191\135\230\147\141\228\189\156\231\130\185\226\128\157\227\128\130"
  },
  {
    X = 3,
    Y = 8,
    Type = TYPE_BLOCKED,
    Name = "\231\166\129\230\173\162\229\140\186",
    Desc = "\231\166\129\230\173\162\232\191\155\229\133\165\239\188\140\231\186\191\232\183\175\230\138\181\232\190\190\230\151\182\228\188\154\232\162\171\230\139\146\231\187\157\227\128\130"
  },
  {
    X = 4,
    Y = 8,
    Type = TYPE_BLOCKED,
    Name = "\231\166\129\230\173\162\229\140\186",
    Desc = "\231\166\129\230\173\162\232\191\155\229\133\165\239\188\140\231\186\191\232\183\175\230\138\181\232\190\190\230\151\182\228\188\154\232\162\171\230\139\146\231\187\157\227\128\130"
  },
  {
    X = 3,
    Y = 9,
    Type = TYPE_BLOCKED,
    Name = "\231\166\129\230\173\162\229\140\186",
    Desc = "\231\166\129\230\173\162\232\191\155\229\133\165\239\188\140\231\186\191\232\183\175\230\138\181\232\190\190\230\151\182\228\188\154\232\162\171\230\139\146\231\187\157\227\128\130"
  },
  {
    X = 4,
    Y = 9,
    Type = TYPE_BLOCKED,
    Name = "\231\166\129\230\173\162\229\140\186",
    Desc = "\231\166\129\230\173\162\232\191\155\229\133\165\239\188\140\231\186\191\232\183\175\230\138\181\232\190\190\230\151\182\228\188\154\232\162\171\230\139\146\231\187\157\227\128\130"
  },
  {
    X = 2,
    Y = 6,
    Type = TYPE_REWARD,
    Name = "\229\165\150\229\138\177\229\140\186 +2",
    Desc = "\231\187\143\232\191\135\230\151\182\230\129\162\229\164\141 2 \231\130\185\228\189\147\229\138\155\239\188\140\230\156\128\233\171\152\228\184\141\232\182\133\232\191\135 40\227\128\130"
  },
  {
    X = 5,
    Y = 5,
    Type = TYPE_REWARD,
    Name = "\229\165\150\229\138\177\229\140\186 +2",
    Desc = "\231\187\143\232\191\135\230\151\182\230\129\162\229\164\141 2 \231\130\185\228\189\147\229\138\155\239\188\140\230\156\128\233\171\152\228\184\141\232\182\133\232\191\135 40\227\128\130"
  },
  {
    X = 7,
    Y = 7,
    Type = TYPE_COST,
    Name = "\230\182\136\232\128\151\229\140\186 -2",
    Desc = "\231\187\143\232\191\135\233\153\164\229\159\186\231\161\128\230\173\165\232\128\151\229\164\150\239\188\140\233\162\157\229\164\150\230\137\163\233\153\164 2 \231\130\185\228\189\147\229\138\155\227\128\130"
  },
  {
    X = 8,
    Y = 7,
    Type = TYPE_COST,
    Name = "\230\182\136\232\128\151\229\140\186 -2",
    Desc = "\231\187\143\232\191\135\233\153\164\229\159\186\231\161\128\230\173\165\232\128\151\229\164\150\239\188\140\233\162\157\229\164\150\230\137\163\233\153\164 2 \231\130\185\228\189\147\229\138\155\227\128\130"
  },
  {
    X = 3,
    Y = 6,
    Type = TYPE_DIRECTION,
    Name = "\229\144\145\229\143\179\230\150\185\229\144\145\229\140\186",
    Desc = "\231\186\191\232\183\175\229\143\170\232\131\189\230\178\191\231\174\173\229\164\180\230\150\185\229\144\145\232\191\155\229\133\165\229\146\140\231\166\187\229\188\128\227\128\130",
    DirX = 1,
    DirY = 0,
    Angle = 0
  },
  {
    X = 4,
    Y = 2,
    Type = TYPE_DIRECTION,
    Name = "\229\144\145\229\143\179\230\150\185\229\144\145\229\140\186",
    Desc = "\231\186\191\232\183\175\229\143\170\232\131\189\230\178\191\231\174\173\229\164\180\230\150\185\229\144\145\232\191\155\229\133\165\229\146\140\231\166\187\229\188\128\227\128\130",
    DirX = 1,
    DirY = 0,
    Angle = 0
  },
  {
    X = 7,
    Y = 3,
    Type = TYPE_PORTAL_IN,
    Name = "\228\188\160\233\128\129\229\133\165\229\143\163 1",
    Desc = "\232\191\155\229\133\165\229\144\142\231\171\139\229\141\179\231\169\191\230\162\173\232\135\179\229\135\186\229\143\163\239\188\155\229\183\178\229\187\186\231\171\139\229\144\142\229\143\175\233\149\191\230\140\137\229\133\165\229\143\163\230\146\164\233\148\128\230\149\180\230\174\181\228\188\160\233\128\129\232\191\158\230\142\165\227\128\130"
  },
  {
    X = 3,
    Y = 2,
    Type = TYPE_PORTAL_OUT,
    Name = "\228\188\160\233\128\129\229\135\186\229\143\163 1",
    Desc = "\231\169\191\230\162\173\229\144\142\229\156\168\230\173\164\229\164\132\233\149\191\230\140\137\231\187\167\231\187\173\231\187\152\229\136\182\239\188\140\229\133\165\229\143\163\229\146\140\229\135\186\229\143\163\229\144\132\230\182\136\232\128\151 1 \231\130\185\228\189\147\229\138\155\227\128\130"
  },
  {
    X = 1,
    Y = 8,
    Type = TYPE_KEY,
    Name = "\233\146\165\229\140\153\229\140\186 1",
    Desc = "\231\187\143\232\191\135\229\144\142\232\167\163\233\148\129\229\144\140\231\187\132\233\148\129\229\140\186\227\128\130\230\146\164\229\155\158\231\186\191\232\183\175\229\144\142\228\188\154\229\144\140\230\173\165\229\164\177\229\142\187\233\146\165\229\140\153\231\138\182\230\128\129\227\128\130"
  },
  {
    X = 2,
    Y = 8,
    Type = TYPE_LOCK,
    Name = "\233\148\129\229\140\186 1",
    Desc = "\229\191\133\233\161\187\229\133\136\231\187\143\232\191\135\233\146\165\229\140\153\229\140\186 1 \230\137\141\232\131\189\232\191\155\229\133\165\227\128\130"
  }
}
local AUTO_SEGMENTS = {
  {
    {X = 0, Y = 9},
    {X = 0, Y = 8},
    {X = 1, Y = 8},
    {X = 2, Y = 8},
    {X = 2, Y = 7},
    {X = 1, Y = 7},
    {X = 0, Y = 7},
    {X = 0, Y = 6},
    {X = 1, Y = 6},
    {X = 2, Y = 6},
    {X = 3, Y = 6},
    {X = 4, Y = 6},
    {X = 5, Y = 6},
    {X = 5, Y = 5},
    {X = 5, Y = 4},
    {X = 6, Y = 4},
    {X = 7, Y = 4},
    {X = 7, Y = 3}
  },
  {
    {X = 3, Y = 2},
    {X = 4, Y = 2},
    {X = 5, Y = 2},
    {X = 5, Y = 1},
    {X = 6, Y = 1},
    {X = 7, Y = 1},
    {X = 8, Y = 1},
    {X = 9, Y = 1},
    {X = 9, Y = 0}
  }
}

local function _cellKey(X, Y)
  return string.format("%d:%d", X, Y)
end

local function _sameCell(A, B)
  return nil ~= A and nil ~= B and A.X == B.X and A.Y == B.Y
end

local function _copy(Value)
  if type(Value) ~= "table" then
    return Value
  end
  local Result = {}
  for K, V in pairs(Value) do
    Result[K] = _copy(V)
  end
  return Result
end

local function _routeSegments(Route, CellData)
  local Segments = {
    {}
  }
  for Index, Node in ipairs(Route) do
    local Point = CellData[_cellKey(Node.X, Node.Y)]
    local Previous = Route[Index - 1]
    local PreviousPoint = Previous and CellData[_cellKey(Previous.X, Previous.Y)]
    if PreviousPoint and PreviousPoint.Type == TYPE_PORTAL_IN and Point and Point.Type == TYPE_PORTAL_OUT and Point.PairId == PreviousPoint.PairId then
      Segments[#Segments + 1] = {}
    end
    local Segment = Segments[#Segments]
    Segment[#Segment + 1] = Node
  end
  return Segments
end

function c_UMG_FireWorksViewTest_Main:GetDiagnosticLevelConfig()
  local Cells, FallbackPath = _copy(POINTS), {}
  for _, Point in ipairs(Cells) do
    Point.Id = _cellKey(Point.X, Point.Y)
    if Point.Type == TYPE_SHAPE then
      Point.StyleId = "Shape.Generic"
    end
    if Point.Type == TYPE_OPERATION then
      Point.StyleId = "Operation.Mixed"
    end
    if Point.Type == TYPE_DIRECTION then
      Point.Directions = {
        {
          X = Point.DirX,
          Y = Point.DirY
        }
      }
    end
    if Point.Type == TYPE_PORTAL_IN or Point.Type == TYPE_PORTAL_OUT then
      Point.PairId = "1"
    end
    if Point.Type == TYPE_KEY or Point.Type == TYPE_LOCK then
      Point.PairId = "1"
    end
  end
  for _, Segment in ipairs(AUTO_SEGMENTS) do
    for _, Node in ipairs(Segment) do
      FallbackPath[#FallbackPath + 1] = _copy(Node)
    end
  end
  return {
    LevelId = "LegacyDiagnostic10x10",
    GridSize = 10,
    InitialEnergy = 40,
    Cells = Cells,
    PolicyNote = "\230\151\167\229\141\149\230\181\139\230\152\190\229\188\143\233\133\141\231\189\174\239\188\140\233\157\158\228\186\167\229\147\129\229\174\154\230\161\136\239\188\155Q1-Q8 \229\176\154\230\156\170\232\142\183\229\190\151\230\137\185\229\135\134",
    Policy = {
      ChargeStart = false,
      ChargeEnd = true,
      StopAtEnd = false,
      EnergyCap = 40,
      Affordability = "Gross",
      PortalExitEntry = "AllowNormal",
      StarComparison = "Inclusive",
      BelowOneStar = "AwardOne",
      Rollback = "FullPath"
    },
    StarThresholds = {
      0,
      12,
      30
    },
    FallbackPath = FallbackPath,
    Fallback = {
      DelaySeconds = 60,
      PauseOnModal = true,
      PauseInBackground = true,
      ResetTimerOnRedo = false,
      Rechallenge = "Fresh"
    },
    Presentation = {
      ExitConfirmation = "DirtyRoute",
      ExitConfirmText = "\233\128\128\229\135\186\229\144\142\228\184\141\228\188\154\228\191\157\231\149\153\229\189\147\229\137\141\229\188\149\231\186\191\239\188\140\230\152\175\229\144\166\233\128\128\229\135\186\231\131\159\232\138\177\229\136\182\228\189\156\239\188\159",
      ReadyFeedback = {
        ReplayOnReentry = true,
        HoldSeconds = 1.5,
        Text = "\231\131\159\232\138\177\229\136\182\228\189\156\229\174\140\230\136\144"
      },
      StyleVisuals = {
        ["Shape.Generic"] = {
          Name = "\232\175\138\230\150\173\229\189\162\231\138\182 01",
          Inactive = "/Game/UI/Common/Atlas/Icon/Fireworks/Fire_Icon_State/T_Fireworks_Style3_InActive_01.T_Fireworks_Style3_InActive_01",
          Active = "/Game/UI/Common/Atlas/Icon/Fireworks/Fire_Icon_State/T_Fireworks_Style3_Active_01.T_Fireworks_Style3_Active_01"
        }
      },
      Rules = {
        Title = "\231\131\159\232\138\177\229\136\182\228\189\156 \194\183 \229\141\149\230\181\139\232\167\132\229\136\153\232\175\180\230\152\142",
        Content = table.concat({
          "\230\156\172\232\175\180\230\152\142\231\148\168\228\186\142\229\141\149\230\181\139\239\188\155\231\178\190\231\161\174\232\174\161\232\180\185\227\128\129\231\187\136\231\130\185\227\128\129\232\190\147\229\133\165\233\152\136\229\128\188\231\173\137\229\190\133\231\161\174\232\174\164\229\143\163\229\190\132\228\184\141\228\187\163\232\161\168\228\186\167\229\147\129\229\174\154\230\161\136\227\128\130",
          "\228\184\128\227\128\129\231\187\152\229\136\182\229\188\149\231\186\191\n\228\187\142\232\181\183\231\130\185\229\188\128\229\167\139\239\188\140\229\143\170\232\131\189\230\178\191\228\184\138\228\184\139\229\183\166\229\143\179\231\155\184\233\130\187\230\160\188\229\187\182\233\149\191\239\188\155\230\157\190\230\137\139\228\191\157\231\149\153\232\183\175\231\186\191\239\188\140\228\187\142\229\189\147\229\137\141\230\156\171\231\171\175\231\187\167\231\187\173\227\128\130\230\178\191\229\142\159\232\183\175\229\190\132\229\155\158\230\139\150\229\143\175\229\155\158\230\146\164\227\128\130\231\166\129\230\173\162\232\182\138\231\149\140\227\128\129\230\150\156\231\186\191\227\128\129\228\186\164\229\143\137\230\136\150\232\191\155\229\133\165\231\166\129\230\173\162\229\140\186\227\128\130",
          "\228\186\140\227\128\129\229\174\140\230\136\144\232\166\129\230\177\130\n\231\187\143\232\191\135\232\166\129\230\177\130\231\154\132\230\160\183\229\188\143\231\130\185\239\188\140\230\187\161\232\182\179\229\133\168\233\131\168\230\160\183\229\188\143\228\184\142\231\137\185\230\174\138\232\166\129\230\177\130\239\188\140\229\185\182\232\191\158\230\142\165\231\187\136\231\130\185\229\144\142\239\188\140\228\184\187\229\138\168\231\130\185\229\135\187\229\174\140\230\136\144\229\136\182\228\189\156\227\128\130\229\136\176\232\190\190\231\187\136\231\130\185\228\184\141\231\173\137\228\186\142\232\135\170\229\138\168\233\128\154\229\133\179\227\128\130",
          "\228\184\137\227\128\129\228\189\147\229\138\155\228\184\142\232\175\132\229\136\134\n\230\153\174\233\128\154\229\137\141\232\191\155\230\182\136\232\128\151\228\189\147\229\138\155\239\188\140\231\137\185\230\174\138\230\160\188\229\143\166\230\156\137\229\162\158\229\135\143\227\128\130\228\189\147\229\138\155\228\184\186\233\155\182\230\151\182\229\129\156\230\173\162\229\137\141\232\191\155\239\188\140\228\189\134\229\143\175\228\187\165\229\155\158\230\146\164\230\136\150\233\135\141\229\129\154\239\188\155\230\152\159\231\186\167\230\160\185\230\141\174\229\137\169\228\189\153\228\189\147\229\138\155\229\146\140\230\156\172\229\133\179\233\152\136\229\128\188\229\136\164\229\174\154\227\128\130",
          "\229\155\155\227\128\129\231\137\185\230\174\138\229\140\186\229\159\159\n\230\150\185\229\144\145\230\160\188\233\156\128\230\140\137\230\140\135\229\174\154\230\150\185\229\144\145\233\128\154\232\191\135\239\188\155\229\143\150\229\190\151\233\146\165\229\140\153\229\144\142\232\167\163\233\148\129\229\175\185\229\186\148\233\148\129\229\140\186\227\128\130\228\188\160\233\128\129\228\188\154\230\138\138\230\156\171\231\171\175\231\167\187\229\138\168\232\135\179\233\133\141\229\175\185\229\135\186\229\143\163\239\188\140\229\133\165\229\143\163\229\135\186\229\143\163\229\136\134\229\136\171\232\174\161\232\180\185\239\188\155\230\146\164\233\148\128\229\183\178\231\148\168\228\188\160\233\128\129\233\156\128\231\161\174\232\174\164\239\188\140\229\185\182\231\167\187\233\153\164\232\175\165\230\172\161\228\188\160\233\128\129\229\143\138\229\144\142\231\187\173\232\183\175\229\190\132\227\128\130",
          "\228\186\148\227\128\129\233\135\141\229\129\154\228\184\142\230\143\144\231\164\186\n\230\156\137\231\186\191\232\183\175\230\151\182\233\135\141\229\129\154\233\156\128\231\161\174\232\174\164\239\188\140\229\143\150\230\182\136\228\191\157\231\149\153\229\189\147\229\137\141\230\147\141\228\189\156\227\128\130\228\191\157\229\186\149\229\133\165\229\143\163\229\156\168\233\133\141\231\189\174\230\151\182\233\149\191\229\144\142\229\135\186\231\142\176\239\188\140\231\130\185\229\135\187\229\143\170\230\152\190\231\164\186\229\143\130\232\128\131\232\183\175\231\186\191\239\188\140\228\184\141\228\187\163\231\148\187\227\128\129\228\184\141\230\143\144\228\186\164\239\188\155\229\177\128\229\134\133\233\135\141\229\129\154\228\191\157\231\149\153\229\183\178\230\152\190\231\164\186\230\143\144\231\164\186\239\188\140\231\166\187\229\133\179\230\184\133\231\144\134\227\128\130",
          "\229\133\173\227\128\129\229\141\149\230\181\139\232\190\185\231\149\140\n\229\189\147\229\137\141\232\175\138\230\150\173\229\156\176\229\155\190\228\184\141\230\152\175\230\173\163\229\188\143\229\133\179\229\141\161\227\128\130\232\175\166\230\131\133\227\128\129\231\188\169\230\148\190\227\128\129\230\137\139\230\159\132\230\168\161\229\188\143\227\128\129\229\138\168\230\149\136\229\143\138\229\164\150\229\155\180\231\187\147\231\174\151\228\187\141\233\161\187\233\128\144\233\161\185\232\191\144\232\161\140\233\170\140\230\148\182\239\188\155\228\188\160\233\128\129\229\135\186\229\143\163\231\187\173\231\148\187\228\184\142\233\149\191\230\140\137\230\146\164\233\148\128\231\154\132\229\136\134\230\181\129\230\150\185\230\161\136\229\176\154\229\190\133\231\161\174\232\174\164\227\128\130"
        }, [[


]])
      }
    },
    StyleRequirements = {
      {StyleId = "Color.Red", Count = 1},
      {
        StyleId = "Color.Yellow",
        Count = 1
      },
      {StyleId = "Color.Blue", Count = 1},
      {
        StyleId = "Shape.Generic",
        Count = 3
      },
      {
        StyleId = "Operation.Mixed",
        Count = 4
      }
    },
    SpecialRequirements = {
      {
        Kind = "First",
        Target = {StyleId = "Color.Red"},
        ScopeTypes = {
          TYPE_COLOR,
          TYPE_SHAPE,
          TYPE_OPERATION
        },
        When = "Immediate",
        Label = "\229\133\136\231\187\143\232\191\135\231\186\162\232\137\178\230\160\183\229\188\143\231\130\185"
      },
      {
        Kind = "Last",
        Target = {Type = TYPE_OPERATION},
        ScopeTypes = {
          TYPE_COLOR,
          TYPE_SHAPE,
          TYPE_OPERATION
        },
        When = "StylesComplete",
        Label = "\230\156\128\229\144\142\231\187\143\232\191\135\230\147\141\228\189\156\231\130\185"
      },
      {
        Kind = "Visit",
        Target = {Type = TYPE_PORTAL_IN},
        Count = 1,
        When = "Immediate",
        Label = "\229\191\133\233\161\187\231\187\143\232\191\135\228\188\160\233\128\129\229\140\186"
      },
      {
        Kind = "Visit",
        Target = {Type = TYPE_DIRECTION},
        Count = 1,
        When = "Immediate",
        Label = "\229\191\133\233\161\187\231\187\143\232\191\135\230\150\185\229\144\145\229\140\186"
      },
      {
        Kind = "Avoid",
        Target = {Type = TYPE_COST},
        When = "AtEnd",
        Label = "\228\184\141\229\190\151\231\187\143\232\191\135\230\182\136\232\128\151\229\140\186"
      }
    }
  }
end

function c_UMG_FireWorksViewTest_Main:_SetLevelConfig(Config)
  local Model, Error = PuzzleRules.New(Config)
  if not Model then
    return nil, Error
  end
  local Owned = Model:GetConfig()
  local ValidHint, HintError = Model:ValidateRoute(Owned.FallbackPath, true)
  if not ValidHint then
    return nil, {
      Code = "FallbackPath",
      Details = HintError and HintError.Code
    }
  end
  local HintSession, SessionError = PuzzleHint.New(Model)
  if not HintSession then
    return nil, SessionError
  end
  local Presentation = Owned.Presentation
  local Feedback = type(Presentation) == "table" and Presentation.ReadyFeedback
  if type(Presentation) ~= "table" or Presentation.ExitConfirmation ~= "DirtyRoute" and Presentation.ExitConfirmation ~= "Always" or type(Presentation.ExitConfirmText) ~= "string" or Presentation.ExitConfirmText == "" or type(Feedback) ~= "table" or type(Feedback.ReplayOnReentry) ~= "boolean" or type(Feedback.HoldSeconds) ~= "number" or Feedback.HoldSeconds ~= Feedback.HoldSeconds or Feedback.HoldSeconds < 0 or Feedback.HoldSeconds == math.huge then
    return nil, {
      Code = "PresentationPolicy"
    }
  end
  local Rules = Presentation.Rules
  if Feedback.Text ~= nil and ("string" ~= type(Feedback.Text) or not Feedback.Text:find("%S")) then
    return nil, {
      Code = "ReadyFeedbackText"
    }
  end
  if nil ~= Rules and (not (type(Rules) == "table" and "string" == type(Rules.Title) and Rules.Title:find("%S")) or "string" ~= type(Rules.Content)) then
    return nil, {
      Code = "RulesPresentation"
    }
  end
  local StyleVisuals, VisualError = PuzzleVisuals.Build(Owned)
  if not StyleVisuals then
    return nil, VisualError
  end
  for StyleId, Visual in pairs(StyleVisuals) do
    if not Visual.Missing then
      Visual.InactiveResource = self:_LoadVisualResource(Visual.Inactive)
      Visual.ActiveResource = self:_LoadVisualResource(Visual.Active)
      if not Visual.InactiveResource or not Visual.ActiveResource then
        return nil, {
          Code = "StyleVisualAsset",
          Details = StyleId
        }
      end
    end
  end
  local CellData, Start, Finish = {}
  for _, Point in ipairs(Owned.Cells) do
    CellData[_cellKey(Point.X, Point.Y)] = Point
    if Point.Type == TYPE_START then
      Start = Point
    end
    if Point.Type == TYPE_END then
      Finish = Point
    end
  end
  self:_ClearHintVisuals()
  self:_StopReadyFeedback()
  self:_StopScoreAnimations()
  self.ScoreActive, self.ScoreLayoutSignature = {}, nil
  self.RulesModel, self.LevelConfig, self.CellData = Model, Owned, CellData
  self.PresentationPolicy = _copy(Presentation)
  self.StyleVisuals = StyleVisuals
  self.bObservedReady, self.bReadyPlayed = false, false
  self.HintSession, self.HintVisualTime = HintSession, 0
  self.StartCell, self.EndCell = Start, Finish
  self.PendingPortalPlan, self.SubmittedResult = nil, nil
  if "Rules" == self.ResultMode then
    self:_CloseAllOverlays()
  end
  self:_RecalculateRouteState()
  return true
end

function c_UMG_FireWorksViewTest_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Back_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Back_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Back_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Back_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Back_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ZoomPercent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ZoomPercent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ZoomPercent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ZoomPercent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ZoomPercent_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ZoomPercent_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ZoomPercent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_Zoom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slider_Zoom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slider_Zoom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Zoom_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Zoom_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Zoom_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialRequirements_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_SpecialRequirements_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SpecialRequirements_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialRequirements_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SpecialRequirements_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialRequirements_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SpecialRequirements_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SpecialTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_SpecialTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SpecialTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SpecialTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SpecialTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_SpecialRequirements_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_SpecialRequirements_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_SpecialRequirements_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_SpecialRequirements_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EventLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EventLog_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Feedback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Feedback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Feedback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Feedback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Feedback_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Feedback_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Feedback_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Progress_Stars_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Progress_Stars_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Progress_Stars_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Progress_Stars_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Progress_Stars_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Progress_Stars_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EnergyDetail_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EnergyDetail_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EnergyDetail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EnergyDetail_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EnergyDetail_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EnergyDetail_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EnergyDetail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_State_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_State_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_State_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Recipe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Recipe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Recipe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Recipe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Recipe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Recipe_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Recipe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScrollBox_LeftInfo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_LeftInfo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_LeftInfo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_LeftInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Hint_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Hint_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Hint_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Hint_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Hint_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Hint_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Hint_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hint_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Hint_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ModalDimmer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ModalDimmer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ModalDimmer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ModalDimmer_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Panel_ModalDimmer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RunChecks_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RunChecks_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RunChecks_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RunChecks_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RunChecks_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TestChecklist_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_TestChecklist_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TestChecklist_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_TestChecklist_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TestChecklist_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TestChecklist_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_TestChecklist_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Redo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Redo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Redo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Redo_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Redo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Undo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Undo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Undo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Undo_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Undo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ToolStatus_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ToolStatus_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ToolStatus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ToolStatus_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ToolStatus_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ToolStatus_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ToolStatus_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_FocusApply_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_FocusApply_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_FocusApply_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_FocusApply_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_FocusApply_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Fit_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Fit_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Fit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Fit_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Fit_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_NextCraft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_NextCraft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_NextCraft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_NextCraft_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_NextCraft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Result_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Result_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Result_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Result_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Result_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Result_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Result_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Result_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Result_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Cancel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Cancel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Cancel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Cancel_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Cancel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Confirm_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Confirm_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Confirm_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Confirm_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Confirm_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Confirm_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Confirm_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Confirm_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Confirm_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ZoomOut_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ZoomIn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Craft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Craft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Craft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Craft_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Craft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Clear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Clear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Clear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Clear_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Clear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Repair_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Repair_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Repair_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Repair_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Repair_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_LoadBroken_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_LoadBroken_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_LoadBroken_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_LoadBroken_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_LoadBroken_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FireWorksView_Test_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FireWorksView_Test_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FireWorksView_Test_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FireWorksView_Test_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestEvent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_LatestEvent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_LatestEvent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestEvent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_LatestEvent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReadyFeedback_NS_UIFX_Center_Burst_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReadyFeedback_NS_UIFX_Center_Burst_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ReadyFeedback_NS_UIFX_Center_Burst_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_NS_UIFX_Center_Burst_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ReadyFeedback_NS_UIFX_Particle_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReadyFeedback_NS_UIFX_Particle_Loop_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ReadyFeedback_NS_UIFX_Particle_Loop_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_NS_UIFX_Particle_Loop_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ReadyFeedback_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReadyFeedback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ReadyFeedback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Rules_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Rules_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Rules_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Rules_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Rules_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_Slot_ActionBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_Slot_ActionBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_Slot_ActionBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_Slot_ActionBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_Title_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_Title_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_Title_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_Title_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_SPScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_SPScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_SPScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_SPScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_TextBlock_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RulesPopup_TextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_TextBlock_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_TextBlock_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_ScoreProgress_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_ScoreProgress_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_ScoreProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_ScoreProgress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_ScoreProgress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_ScoreProgress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScorePlot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScorePlot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScorePlot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScorePlot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScoreMarker_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScoreMarker_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScoreMarker_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScoreMarker_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_Img_Flower_Dark_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_1_Img_Flower_Dark_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_1_Img_Flower_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_Img_Flower_Dark_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_Img_Flower_Dark_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_Img_Flower_Dark_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_Img_Flower_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_1_Img_Flower_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_1_Img_Flower_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_Img_Flower_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_Img_Flower_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_Img_Flower_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_VX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_VX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_VX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarThreshold_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarThreshold_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarThreshold_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarThreshold_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarThreshold_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreTick_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreTick_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreTick_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreTick_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScoreMarker_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScoreMarker_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScoreMarker_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScoreMarker_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_Img_Flower_Dark_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_2_Img_Flower_Dark_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_2_Img_Flower_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_Img_Flower_Dark_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_Img_Flower_Dark_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_Img_Flower_Dark_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_Img_Flower_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_2_Img_Flower_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_2_Img_Flower_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_Img_Flower_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_Img_Flower_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_Img_Flower_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_VX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_VX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_VX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarThreshold_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarThreshold_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarThreshold_2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarThreshold_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarThreshold_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreTick_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreTick_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreTick_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreTick_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScoreMarker_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScoreMarker_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScoreMarker_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScoreMarker_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_Img_Flower_Dark_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_3_Img_Flower_Dark_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_3_Img_Flower_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_Img_Flower_Dark_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_Img_Flower_Dark_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_Img_Flower_Dark_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_Img_Flower_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_3_Img_Flower_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_3_Img_Flower_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_Img_Flower_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_Img_Flower_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_Img_Flower_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_VX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_VX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_VX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarThreshold_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarThreshold_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarThreshold_3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarThreshold_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarThreshold_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreTick_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreTick_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreTick_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreTick_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    WrapBox_StyleRequirements_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WrapBox_StyleRequirements_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    WrapBox_StyleRequirements_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WrapBox_StyleRequirements_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_1_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_1_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_2_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_2_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_3_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_3_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_3_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_4_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_4_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_4_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_4_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_5_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_5_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_5_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_5_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_6_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_6_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_6_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_6_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_7_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_7_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_7_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_7_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_7_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_8_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_8_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_8_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_8_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_8_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_8_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_8_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_8_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_8_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_8_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_8_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_8_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_8_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_8_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_8_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_8_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_8_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_8_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_8_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_9_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_9_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_9_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_9_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_9_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_9_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_9_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_9_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_9_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_9_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_9_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_9_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_9_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_9_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_9_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_9_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_9_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_9_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_9_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_10_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_10_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_10_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_10_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_10_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_10_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_10_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_10_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_10_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_10_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_10_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_10_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_10_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_10_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_10_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_10_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_10_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_10_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_10_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.DelegateHandles = {}
  assert(self:_SetLevelConfig(self:GetDiagnosticLevelConfig()))
  self.ElementHandles = {}
  self.ConnectionHandles = {}
  self.HintHandles = {}
  self.bSessionVisible = false
  self.DebugLog = {}
  self.State = STATE_EDITING
  self.ModalMode = nil
  self.ResultMode = nil
  self.bToolsVisible = false
  self.bNativeViewUnavailable = false
  self.bSyncingZoom = false
  self.bDrawing = false
  self.bPanning = false
  self.Toast = "\229\135\134\229\164\135\229\176\177\231\187\170"
end

function c_UMG_FireWorksViewTest_Main:OnUnInitialize()
  self:_StopReadyFeedback()
  self:_StopScoreAnimations()
  self.InputCycles = {}
  self:_EndHintSession()
  self:_CloseAllOverlays()
  self:_UnbindDelegates()
  local View = self:_GetView()
  if nil ~= View then
    View:ExitDragMode()
    View:SetIsEnabled(false)
    pcall(function()
      View:ClearEndpointIndicator()
    end)
  end
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_FireWorksViewTest_Main:OnShow()
  self.bSessionVisible = true
  self.bExitRequested = false
  self.InputCycles = {}
  self.bNativeClockUnavailable = false
  self.HintSession:Enter()
  self.HintVisualTime = 0
  if self.ParentSubModule then
    self.ParentSubModule.ActivePuzzleController = self
  end
  _SP.SPUtil.ShowMouseCursor(true, CURSOR_OWNER)
  self:_BindDelegates()
  self:_ConfigureView()
  self:_ResetRoute("\233\149\191\230\140\137\229\183\166\228\184\139\232\167\146\232\181\183\231\130\185\239\188\140\229\188\128\229\167\139\231\187\152\229\136\182\231\131\159\232\138\177\229\188\149\231\186\191")
  self:_RefreshToolVisibility()
end

function c_UMG_FireWorksViewTest_Main:OnHidden()
  self:_StopReadyFeedback()
  self:_StopScoreAnimations()
  self.InputCycles = {}
  self:_EndHintSession()
  self:_CloseAllOverlays()
  local View = self:_GetView()
  if nil ~= View then
    View:ExitDragMode()
    View:SetIsEnabled(false)
    pcall(function()
      View:ClearEndpointIndicator()
    end)
  end
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_FireWorksViewTest_Main:_GetView()
  return self.WidgetBP and self.WidgetBP.FireWorksView_Test
end

function c_UMG_FireWorksViewTest_Main:_SetText(Name, Value)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if nil ~= Widget then
    Widget:SetText(tostring(Value or ""))
  end
end

function c_UMG_FireWorksViewTest_Main:_SetVisible(Name, bVisible)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if nil ~= Widget then
    Widget:SetVisibility(bVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_FireWorksViewTest_Main:_SetEnabled(Name, bEnabled)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if nil ~= Widget then
    Widget:SetIsEnabled(bEnabled)
  end
end

function c_UMG_FireWorksViewTest_Main:_SetButtonColor(Name, R, G, B, A)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if nil ~= Widget then
    Widget:SetBackgroundColor(UE.FLinearColor(R, G, B, A or 1.0))
  end
end

function c_UMG_FireWorksViewTest_Main:_AddDelegate(Handle)
  if nil ~= Handle then
    self.DelegateHandles[#self.DelegateHandles + 1] = Handle
  end
end

function c_UMG_FireWorksViewTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  local View = self:_GetView()
  if nil == View then
    _SP.Logger.LogWarn(LOG_PREFIX .. " FireWorksView_Test was not found")
    return
  end
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksGridCell(View.OnSelected, self, self._OnSelected))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksDragRequest(View.OnDragModeRequested, self, self._OnDragModeRequested))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksBool(View.OnDragEnded, self, self._OnDragEnded))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksGridCell(View.OnConnectionDragReached, self, self._OnConnectionDragReached))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksScalarPosition(View.OnMouseWheelInput, self, self._OnMouseWheelInput))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksScalarPosition(View.OnTouchPinchInput, self, self._OnTouchPinchInput))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksBool(View.OnMoveLerpCompleted, self, self._OnMoveLerpCompleted))
  self:_AddDelegate(_SP.DelegateEntry:RegisterCPPDelegate_FireWorksBool(View.OnZoomLerpCompleted, self, self._OnZoomLerpCompleted))
  local Popup = self.WidgetBP and self.WidgetBP.RulesPopup
  local CloseGroup = Popup and Popup.UMG_Popup_Top and Popup.UMG_Popup_Top.UMG_Common_Btn_CloseGroup
  if CloseGroup and CloseGroup.Btn_ClickArea then
    self:_AddDelegate(_SP.DelegateEntry:RegisterMulticastCPPDelegate(CloseGroup.Btn_ClickArea.OnClicked, self, self._OnRulesCloseClicked))
  end
end

function c_UMG_FireWorksViewTest_Main:_UnbindDelegates()
  for _, Handle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.DelegateHandles = {}
end

function c_UMG_FireWorksViewTest_Main:_LoadVisualClass(ClassPath)
  return UE.LoadClass(ClassPath)
end

function c_UMG_FireWorksViewTest_Main:_LoadVisualResource(ResourcePath)
  return UE.LoadObject(ResourcePath)
end

function c_UMG_FireWorksViewTest_Main:_ConfigureView()
  local View = self:_GetView()
  if nil == View then
    return
  end
  View:SetGridSize(self.LevelConfig.GridSize, self.LevelConfig.GridSize)
  View:SetDragSpeed(1.0)
  View:RegisterSimpleConnectionStyle(CONNECTION_STYLE, UE.FLinearColor(1.0, 0.7, 0.2, 1.0), 9.0)
  View:RegisterSimpleConnectionStyle(HINT_CONNECTION_STYLE, UE.FLinearColor(0.3, 0.78, 1.0, 0.48), 6.0)
  View:ClearConnections()
  self.ConnectionHandles, self.HintHandles = {}, {}
  View:ClearElements()
  self.ElementHandles = {}
  for _, Config in pairs(STYLE_CONFIG) do
    local WidgetClass = self:_LoadVisualClass(Config.Class)
    if nil ~= WidgetClass then
      View:RegisterElementStyle(Config.ID, WidgetClass, 1, 1, 100, 100 + Config.ID, 0.36, UE.FLinearColor(0.95, 0.78, 0.32, 1.0))
    else
      _SP.Logger.LogWarn(LOG_PREFIX .. " failed to load icon class: " .. tostring(Config.Class))
    end
  end
  for _, Point in ipairs(self.LevelConfig.Cells) do
    local Config = STYLE_CONFIG[Point.Type]
    local Handle = Config and View:AddElement(Config.ID, Point.X, Point.Y) or -1
    if nil ~= Handle and Handle >= 0 then
      local Key = _cellKey(Point.X, Point.Y)
      self.ElementHandles[Key] = Handle
      local Widget = View:GetElementWidget(Handle)
      if nil ~= Widget then
        Widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
        Widget:SetRenderOpacity(Point.Type == TYPE_START and 1.0 or 0.58)
        if nil ~= Point.Angle then
          pcall(function()
            Widget:SetRenderTransformAngle(Point.Angle)
          end)
        end
      end
    end
  end
  local FocusClass = self:_LoadVisualClass(FOCUS_CLASS)
  if nil ~= FocusClass then
    View:SetFocusWidgetClass(FocusClass)
    View:SetFocusVisible(true)
  end
  View:SetFocusTarget(self.StartCell.X, self.StartCell.Y, 0.0)
  View:SetViewOffset(UE.FVector2D(0.0, 0.0))
  local Ready = pcall(function()
    View:ConfigureZoomRange(VIEW_MAX_ZOOM * VIEW_MIN_ZOOM_RATIO, VIEW_MAX_ZOOM, false)
    View:SetZoomProgress(0, self:_GetViewCenter())
    View:ClearEndpointIndicator()
  end)
  self.bNativeViewUnavailable = not Ready
  if not Ready then
    self:_Record("\229\189\147\229\137\141\229\142\159\231\148\159\231\137\136\230\156\172\231\188\186\229\176\145\231\188\169\230\148\190/\229\177\143\229\164\150\231\187\136\231\130\185\230\142\165\229\143\163\239\188\155\232\175\183\229\174\140\230\136\144 C++/UHT \230\158\132\229\187\186\229\144\142\233\135\141\229\188\128\230\181\139\232\175\149")
  else
    local Handle = self.ElementHandles[_cellKey(self.EndCell.X, self.EndCell.Y)]
    local EndWidget = Handle and View:GetElementWidget(Handle)
    local Installed = pcall(function()
      assert(EndWidget and EndWidget.Img_End, "endpoint image unavailable")
      View:SetEndpointIndicator(self.EndCell.X, self.EndCell.Y, EndWidget.Img_End)
    end)
    if not Installed then
      self:_Record("\231\187\136\231\130\185\229\155\190\230\160\135\230\156\170\229\176\177\231\187\170\239\188\140\230\156\170\229\174\137\232\163\133\229\177\143\229\164\150\230\140\135\231\164\186\239\188\155\230\178\161\230\156\137\228\189\191\231\148\168\229\174\154\228\189\141\230\140\137\233\146\174\230\155\191\228\187\163")
    end
  end
  self:_RefreshZoomControls()
end

function c_UMG_FireWorksViewTest_Main:_CurrentSegment()
  return self.Segments and self.Segments[#self.Segments] or nil
end

function c_UMG_FireWorksViewTest_Main:_CurrentTail()
  local Segment = self:_CurrentSegment()
  return Segment and Segment[#Segment] or nil
end

function c_UMG_FireWorksViewTest_Main:_GetRequirements()
  return self.RulesModel:GetState().SpecialResults
end

function c_UMG_FireWorksViewTest_Main:_RecalculateRouteState()
  local State, Route = self.RulesModel:GetState(), self.RulesModel:GetRoute()
  self.RuleState, self.Visited, self.KeysByPair = State, State.Visited, State.Keys
  self.Energy, self.EnergySpent, self.EnergyRecovered = State.Energy, State.EnergySpent, State.EnergyRecovered
  self.StyleCount, self.RequiredStyleCount = State.StyleCompleted, State.StyleTotal
  self.SpecialPassCount, self.RouteComplete, self.AtEnd = State.SpecialCompleted, State.Ready, State.AtEnd
  self.PortalUsed, self.HasKey = next(State.PortalPairs) ~= nil, next(State.Keys) ~= nil
  self.UnlockedLock = self.HasKey
  self.FirstStyleType, self.FirstStyleId, self.LastStyleType = nil, nil, nil
  self.DirectionVisited, self.CostVisited = false, false
  self.Segments = _routeSegments(Route, self.CellData)
  if self.HintSession then
    self.HintSession:ObserveReady(State.Ready)
  end
  self:_ObserveReadyFeedback(State.Ready)
  for _, Node in ipairs(Route) do
    local Point = self.CellData[_cellKey(Node.X, Node.Y)]
    if Point then
      if Point.Type == TYPE_COLOR or Point.Type == TYPE_SHAPE or Point.Type == TYPE_OPERATION then
        if nil == self.FirstStyleType then
          self.FirstStyleType, self.FirstStyleId = Point.Type, Point.StyleId
        end
        self.LastStyleType = Point.Type
      elseif Point.Type == TYPE_DIRECTION then
        self.DirectionVisited = true
      elseif Point.Type == TYPE_COST then
        self.CostVisited = true
      end
    end
  end
end

function c_UMG_FireWorksViewTest_Main:_RebuildConnections()
  local View = self:_GetView()
  if nil == View then
    return
  end
  for _, Handle in ipairs(self.ConnectionHandles or {}) do
    View:RemoveConnection(Handle)
  end
  self.ConnectionHandles = {}
  for _, Segment in ipairs(self.Segments or {}) do
    local Handle = View:AddConnection(CONNECTION_STYLE, 0)
    if nil ~= Handle and Handle >= 0 then
      self.ConnectionHandles[#self.ConnectionHandles + 1] = Handle
      for _, Node in ipairs(Segment) do
        View:AddConnectionNode(Handle, Node.X, Node.Y)
      end
    end
  end
end

function c_UMG_FireWorksViewTest_Main:_ClearHintVisuals()
  local View = self:_GetView()
  if View then
    for _, Handle in ipairs(self.HintHandles or {}) do
      View:RemoveConnection(Handle)
    end
  end
  self.HintHandles = {}
end

function c_UMG_FireWorksViewTest_Main:_EndHintSession()
  self.bSessionVisible = false
  if self.ParentSubModule and self.ParentSubModule.ActivePuzzleController == self then
    self.ParentSubModule.ActivePuzzleController = nil
  end
  if self.HintSession then
    self.HintSession:Exit()
  end
  self:_ClearHintVisuals()
  self:_SetVisible("Button_Hint", false)
end

function c_UMG_FireWorksViewTest_Main:_RefreshHintControls()
  if not self.HintSession then
    return
  end
  local Hint = self.HintSession:GetState()
  local Visible = self.bSessionVisible and Hint.Available and self.State == STATE_EDITING
  self:_SetVisible("Button_Hint", Visible)
  self:_SetEnabled("Button_Hint", Visible and self.ModalMode == nil and nil == self.ResultMode)
  self:_SetText("Text_Hint", Hint.Viewed and "\232\183\175\231\186\191\230\143\144\231\164\186\229\183\178\230\152\190\231\164\186" or "\230\159\165\231\156\139\232\183\175\231\186\191\230\143\144\231\164\186")
  local Button = self.WidgetBP and self.WidgetBP.Button_Hint
  if Button and Visible then
    local Time = self.HintVisualTime or 0
    local Pulse = Hint.Flashing and 0.78 + 0.22 * math.cos(Time * 5) or 1
    Button:SetRenderOpacity(math.min(1, Time / 0.2) * Pulse)
  end
end

function c_UMG_FireWorksViewTest_Main:_OnSessionTick(DeltaTime)
  if not self.bSessionVisible then
    return
  end
  self:_AdvanceReadyFeedback(DeltaTime)
  self:_RefreshScoreLayout()
  self:_RefreshZoomControls()
  if self.bNativeClockUnavailable then
    return
  end
  local View = self:_GetView()
  local NativeReady, Foreground = pcall(function()
    return nil ~= View and View:IsApplicationActive() or false
  end)
  if not NativeReady then
    self.bNativeClockUnavailable = true
    self:_Record("\229\189\147\229\137\141\229\142\159\231\148\159\231\137\136\230\156\172\231\188\186\229\176\145\228\191\157\229\186\149\230\151\182\233\146\159\230\142\165\229\143\163\239\188\155\232\175\183\229\174\140\230\136\144 C++/UHT \230\158\132\229\187\186\229\144\142\233\135\141\229\188\128\230\181\139\232\175\149")
    self:_RefreshAll()
    return
  end
  local Changed, Error = self.HintSession:Advance(DeltaTime, {
    Visible = self.bSessionVisible,
    Modal = self.ModalMode ~= nil or nil ~= self.ResultMode,
    Foreground = Foreground,
    Ready = self.RuleState.Ready,
    Settled = self.State == STATE_COMPLETED
  })
  if Error then
    return
  end
  if Changed then
    self.HintVisualTime = 0
  end
  if Foreground then
    self.HintVisualTime = (self.HintVisualTime or 0) + DeltaTime
  end
  self:_RefreshHintControls()
end

function c_UMG_FireWorksViewTest_Main:_PlayReadyAnimation(Name, Callback, Generation)
  local Widget = self.WidgetBP and self.WidgetBP.ReadyFeedback
  if not Widget then
    return false
  end
  local Success, Started = pcall(function()
    return self:PlayUserWidgetAnimation({
      WidgetBP = Widget,
      AnimationName = Name,
      LuaObject = self,
      Callback = Callback,
      CallbackParams = {Generation},
      AnimationParams = {
        StartAtTime = 0,
        NumLoopsToPlay = 1,
        PlayMode = 0,
        PlaybackSpeed = 1,
        RestoreState = false
      }
    })
  end)
  if Success and true == Started then
    return true
  end
  self:_Record("\229\136\182\228\189\156\229\174\140\230\136\144\230\143\144\231\164\186\229\138\168\231\148\187\230\156\170\232\181\183\230\146\173\239\188\140\232\175\183\230\163\128\230\159\165\229\138\168\231\148\187\230\146\173\230\148\190\229\153\168\229\143\138\232\181\132\230\186\144\239\188\154" .. Name)
  return false
end

function c_UMG_FireWorksViewTest_Main:_StopReadyFeedback()
  self.ReadyFeedbackGeneration = (self.ReadyFeedbackGeneration or 0) + 1
  local WasPlaying = self.ReadyFeedbackPhase ~= nil
  self.ReadyFeedbackPhase, self.ReadyHoldRemaining = nil, nil
  local Widget = self.WidgetBP and self.WidgetBP.ReadyFeedback
  if Widget and WasPlaying then
    self:StopUserWidgetAnimation(Widget, "Common_In")
    self:StopUserWidgetAnimation(Widget, "Common_Out")
  end
  self:_SetVisible("ReadyFeedback", false)
end

function c_UMG_FireWorksViewTest_Main:_RefreshReadyFeedbackText()
  local Widget = self.WidgetBP and self.WidgetBP.ReadyFeedback
  local Label = Widget and Widget:GetWidgetFromName("Text_Tip")
  if not Label then
    return
  end
  if self.ReadyFeedbackTextOwner ~= Label then
    self.ReadyFeedbackTextOwner, self.ReadyFeedbackDefaultText = Label, Label:GetText()
  end
  Label:SetText(self.PresentationPolicy.ReadyFeedback.Text or self.ReadyFeedbackDefaultText)
end

function c_UMG_FireWorksViewTest_Main:_ObserveReadyFeedback(Ready)
  local WasReady = self.bObservedReady == true
  self.bObservedReady = true == Ready
  if not (Ready and self.State == STATE_EDITING and self.bSessionVisible) or self.bExitRequested then
    if self.ReadyFeedbackPhase then
      self:_StopReadyFeedback()
    end
    return
  end
  if WasReady or self.ModalMode or self.ResultMode then
    return
  end
  local Policy = self.PresentationPolicy.ReadyFeedback
  if self.bReadyPlayed and not Policy.ReplayOnReentry then
    return
  end
  self.bReadyPlayed = true
  local Widget = self.WidgetBP and self.WidgetBP.ReadyFeedback
  if not Widget then
    return
  end
  self:_StopReadyFeedback()
  self:_RefreshReadyFeedbackText()
  local Generation = self.ReadyFeedbackGeneration
  self.ReadyFeedbackPhase = "In"
  Widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  if not self:_PlayReadyAnimation("Common_In", self._OnReadyFeedbackInFinished, Generation) then
    self:_OnReadyFeedbackInFinished(Generation)
  end
end

function c_UMG_FireWorksViewTest_Main:_OnReadyFeedbackInFinished(Generation)
  if not (Generation == self.ReadyFeedbackGeneration and self.ReadyFeedbackPhase == "In" and self.bSessionVisible) or self.State ~= STATE_EDITING or not self.RuleState.Ready then
    return
  end
  self.ReadyFeedbackPhase = "Hold"
  self.ReadyHoldRemaining = self.PresentationPolicy.ReadyFeedback.HoldSeconds
end

function c_UMG_FireWorksViewTest_Main:_AdvanceReadyFeedback(DeltaTime)
  if self.ReadyFeedbackPhase ~= "Hold" or type(DeltaTime) ~= "number" or DeltaTime ~= DeltaTime or DeltaTime < 0 or DeltaTime == math.huge then
    return
  end
  self.ReadyHoldRemaining = math.max(0, self.ReadyHoldRemaining - DeltaTime)
  if self.ReadyHoldRemaining > 0 then
    return
  end
  self.ReadyFeedbackPhase = "Out"
  local Generation = self.ReadyFeedbackGeneration
  if not self:_PlayReadyAnimation("Common_Out", self._OnReadyFeedbackOutFinished, Generation) then
    self:_OnReadyFeedbackOutFinished(Generation)
  end
end

function c_UMG_FireWorksViewTest_Main:_OnReadyFeedbackOutFinished(Generation)
  if Generation ~= self.ReadyFeedbackGeneration or self.ReadyFeedbackPhase ~= "Out" then
    return
  end
  self.ReadyFeedbackPhase, self.ReadyHoldRemaining = nil, nil
  self:_SetVisible("ReadyFeedback", false)
end

function c_UMG_FireWorksViewTest_Main:_ShowHint()
  if not self.bSessionVisible or self.State ~= STATE_EDITING or self.ModalMode or self.ResultMode then
    return false
  end
  local Hint, View = self.HintSession:GetState(), self:_GetView()
  if not Hint.Available or not View then
    return false
  end
  if not Hint.RouteVisible or 0 == #self.HintHandles then
    local Handles = {}
    local Success, Error = pcall(function()
      for _, Segment in ipairs(_routeSegments(self.HintSession:GetRoute(), self.CellData)) do
        local Handle = View:AddHintConnection(HINT_CONNECTION_STYLE, 0)
        assert(nil ~= Handle and Handle >= 0, "hint handle rejected")
        Handles[#Handles + 1] = Handle
        for _, Node in ipairs(Segment) do
          assert(View:AddConnectionNode(Handle, Node.X, Node.Y), "hint node rejected")
        end
      end
    end)
    if not Success then
      for _, Handle in ipairs(Handles) do
        View:RemoveConnection(Handle)
      end
      self:_Record("\230\143\144\231\164\186\232\183\175\231\186\191\230\156\170\230\152\190\231\164\186\239\188\140\232\175\183\231\161\174\232\174\164\229\183\178\231\188\150\232\175\145\230\150\176\231\137\136\230\142\167\228\187\182\239\188\154" .. tostring(Error))
      self:_RefreshAll()
      return false
    end
    self:_ClearHintVisuals()
    self.HintHandles = Handles
  end
  assert(self.HintSession:View())
  self:_Record("\229\183\178\230\152\190\231\164\186\228\191\157\229\186\149\232\183\175\231\186\191\239\188\155\229\189\147\229\137\141\229\188\149\231\186\191\228\184\142\228\189\147\229\138\155\228\184\141\229\143\152\239\188\140\232\175\183\230\140\137\230\143\144\231\164\186\232\135\170\232\161\140\229\174\140\230\136\144\229\136\182\228\189\156")
  self:_RefreshAll()
  return true
end

function c_UMG_FireWorksViewTest_Main:_RefreshElementStates()
  local View = self:_GetView()
  if nil == View then
    return
  end
  for Key, Handle in pairs(self.ElementHandles or {}) do
    local Widget = View:GetElementWidget(Handle)
    local Point = self.CellData[Key]
    if nil ~= Widget and nil ~= Point then
      local bActive = self.Visited[Key] == true
      if Point.Type == TYPE_START then
        bActive = true
      elseif Point.Type == TYPE_END then
        bActive = self.AtEnd
      elseif Point.Type == TYPE_LOCK then
        bActive = true == self.KeysByPair[Point.PairId] or self.Visited[Key] == true
      end
      local Visual = Point.StyleId and self.StyleVisuals[Point.StyleId]
      local PairNames = ({
        [TYPE_COLOR] = {
          "Img_Style1_InActive",
          "Img_Style1_Active"
        },
        [TYPE_SHAPE] = {
          "Img_Style3_InActive",
          "Img_Style3_Active"
        },
        [TYPE_OPERATION] = {
          "Img_InActive",
          "Img_Active"
        }
      })[Point.Type]
      if Visual and PairNames then
        self:_ApplyStylePointVisual(Widget, Visual, PairNames, bActive)
      else
        Widget:SetRenderOpacity(bActive and 1.0 or 0.58)
        pcall(function()
          if bActive and Point.Type == TYPE_COST then
            Widget:SetColorAndOpacity(UE.FLinearColor(1.0, 0.34, 0.3, 1.0))
          elseif bActive then
            Widget:SetColorAndOpacity(UE.FLinearColor(1.0, 0.84, 0.42, 1.0))
          else
            Widget:SetColorAndOpacity(UE.FLinearColor(0.9, 0.92, 0.96, 1.0))
          end
        end)
      end
    end
  end
end

function c_UMG_FireWorksViewTest_Main:_ApplyStylePointVisual(Widget, Visual, PairNames, Active)
  local InactiveImage, ActiveImage = Widget[PairNames[1]], Widget[PairNames[2]]
  if not InactiveImage or not ActiveImage then
    return
  end
  InactiveImage:SetBrushResourceObject(Visual.InactiveResource)
  ActiveImage:SetBrushResourceObject(Visual.ActiveResource)
  InactiveImage:SetVisibility(not (Visual.Missing or Active) and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  ActiveImage:SetVisibility(not Visual.Missing and Active and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget:SetRenderOpacity(1)
  Widget:SetColorAndOpacity(UE.FLinearColor(1, 1, 1, 1))
  for _, Name in ipairs({
    "Fx_Img_Glow_1",
    "Fx_Img_Glow",
    "Panel_Icon",
    "VX",
    "Img_Hover",
    "Focus"
  }) do
    local Decoration = Widget:GetWidgetFromName(Name)
    if Decoration then
      Decoration:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_FireWorksViewTest_Main:_RefreshStyleRequirements()
  local BP = self.WidgetBP
  if not BP or not BP.WrapBox_StyleRequirements then
    return
  end
  local Missing = {}
  for Index = 1, 10 do
    local Card, Icon, Check = BP["SizeBox_StyleRequirement_" .. Index], BP["Img_StyleRequirement_" .. Index], BP["Text_StyleCheck_" .. Index]
    local Item = self.RuleState.StyleResults[Index]
    Card:SetVisibility(Item and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
    Check:SetVisibility(Item and Item.Pass and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
    local Visual = Item and self.StyleVisuals[Item.StyleId]
    if Visual and not Visual.Missing then
      Icon:SetBrushResourceObject(Item.Pass and Visual.ActiveResource or Visual.InactiveResource)
      Icon:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
      Card:SetToolTipText(Visual.Name .. (Item.Pass and " \194\183 \229\183\178\229\174\140\230\136\144" or " \194\183 \230\156\170\229\174\140\230\136\144"))
    else
      Icon:SetBrushResourceObject(nil)
      Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
      Card:SetToolTipText(Item and Item.StyleId .. " \194\183 \230\156\170\233\133\141\231\189\174\232\180\180\231\186\184\232\181\132\230\186\144" or "")
      if Item then
        Missing[#Missing + 1] = Item.StyleId
      end
    end
  end
  self:_SetText("Text_EventLog", #Missing > 0 and "\230\156\170\233\133\141\231\189\174\232\180\180\231\186\184\239\188\154" .. table.concat(Missing, "\227\128\129") .. "\n" .. self:_RequirementText() or "")
  self:_SetVisible("Text_EventLog", #Missing > 0)
end

function c_UMG_FireWorksViewTest_Main:_RebuildRouteVisuals()
  self:_RebuildConnections()
  self:_RefreshElementStates()
end

function c_UMG_FireWorksViewTest_Main:_RequirementText()
  local Lines = {}
  for _, Requirement in ipairs(self.RuleState.StyleResults) do
    Lines[#Lines + 1] = (Requirement.Pass and "\226\156\147 " or "\226\151\139 ") .. Requirement.StyleId
  end
  return table.concat(Lines, "\n")
end

function c_UMG_FireWorksViewTest_Main:_SpecialRequirementText()
  local Lines = {}
  for _, Requirement in ipairs(self:_GetRequirements()) do
    local Prefix = Requirement.Pass and "\226\156\147" or Requirement.Fail and "\226\156\149" or "\226\151\139"
    Lines[#Lines + 1] = Prefix .. " " .. Requirement.Label
  end
  return table.concat(Lines, "\n")
end

function c_UMG_FireWorksViewTest_Main:_GetViewCenter()
  local View = self:_GetView()
  if nil ~= View then
    local bSuccess, Size = pcall(function()
      return View:GetCachedGeometry():GetLocalSize()
    end)
    if bSuccess and nil ~= Size and Size.X > 1 and Size.Y > 1 then
      return UE.FVector2D(Size.X * 0.5, Size.Y * 0.5)
    end
  end
  return UE.FVector2D(280.0, 280.0)
end

function c_UMG_FireWorksViewTest_Main:_RefreshZoomControls()
  local View = self:_GetView()
  if not View or self.bNativeViewUnavailable then
    self:_SetEnabled("Slider_Zoom", false)
    self:_SetText("Text_ZoomPercent", "\229\190\133\230\158\132\229\187\186")
    return
  end
  local Success, Progress = pcall(function()
    return View:GetZoomProgress()
  end)
  if not Success then
    self.bNativeViewUnavailable = true
    self:_SetEnabled("Slider_Zoom", false)
    self:_SetText("Text_ZoomPercent", "\229\190\133\230\158\132\229\187\186")
    return
  end
  Progress = math.max(0, math.min(1, Progress))
  local Slider = self.WidgetBP and self.WidgetBP.Slider_Zoom
  if Slider then
    self.bSyncingZoom = true
    if math.abs(Slider:GetValue() - Progress) > 1.0E-4 then
      Slider:SetValue(Progress)
    end
    self.bSyncingZoom = false
  end
  self:_SetEnabled("Slider_Zoom", self.bSessionVisible and self.State == STATE_EDITING and self.ModalMode == nil and nil == self.ResultMode and not self.bExitRequested)
  self:_SetText("Text_ZoomPercent", string.format("%d%%", math.floor(Progress * 100 + 0.5)))
end

function c_UMG_FireWorksViewTest_Main:_RefreshToolVisibility()
  for _, Name in ipairs({
    "Button_LoadBroken",
    "Button_Repair",
    "Button_Undo",
    "Button_Redo",
    "Button_RunChecks",
    "Text_TestChecklist"
  }) do
    self:_SetVisible(Name, self.bToolsVisible)
  end
end

function c_UMG_FireWorksViewTest_Main:_GetScoreStar(Index)
  return self.WidgetBP and self.WidgetBP["ScoreStar_" .. Index]
end

function c_UMG_FireWorksViewTest_Main:_SetScoreStarAppearance(Index, Active)
  local Star = self:_GetScoreStar(Index)
  if not (Star and Star.Img_Flower_Dark and Star.Img_Flower_Light) or not Star.VX then
    return false
  end
  Star.Img_Flower_Dark:SetVisibility(Active and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.HitTestInvisible)
  Star.Img_Flower_Dark:SetRenderOpacity(1)
  Star.Img_Flower_Light:SetVisibility(Active and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  Star.Img_Flower_Light:SetRenderOpacity(Active and 1 or 0)
  Star.VX:SetVisibility(UE.ESlateVisibility.Collapsed)
  Star.VX:SetRenderOpacity(0)
  return true
end

function c_UMG_FireWorksViewTest_Main:_StopScoreAnimation(Index)
  local Entry = self.ScoreAnimations and self.ScoreAnimations[Index]
  if Entry then
    self.ScoreAnimations[Index] = nil
    self:StopUserWidgetAnimation(Entry.Widget, "Ainm_Light")
  end
  self:_SetScoreStarAppearance(Index, self.ScoreActive and self.ScoreActive[Index] == true)
end

function c_UMG_FireWorksViewTest_Main:_StopScoreAnimations()
  local Old = self.ScoreAnimations or {}
  self.ScoreAnimations = {}
  for Index, Entry in pairs(Old) do
    self:StopUserWidgetAnimation(Entry.Widget, "Ainm_Light")
    self:_SetScoreStarAppearance(Index, self.ScoreActive and self.ScoreActive[Index] == true)
  end
end

function c_UMG_FireWorksViewTest_Main:_OnScoreActivationFinished(Index, Serial)
  local Entry = self.ScoreAnimations and self.ScoreAnimations[Index]
  if not (Entry and Entry.Serial == Serial and self.bSessionVisible) or self.bExitRequested then
    return
  end
  self.ScoreAnimations[Index] = nil
  self:_SetScoreStarAppearance(Index, self.ScoreActive[Index] == true)
end

function c_UMG_FireWorksViewTest_Main:_PlayScoreActivation(Index)
  self:_StopScoreAnimation(Index)
  local Star = self:_GetScoreStar(Index)
  if not Star then
    return
  end
  self.ScoreAnimationSerial = (self.ScoreAnimationSerial or 0) + 1
  local Serial = self.ScoreAnimationSerial
  self.ScoreAnimations[Index] = {Widget = Star, Serial = Serial}
  local Success, Started = pcall(function()
    return self:PlayUserWidgetAnimation({
      WidgetBP = Star,
      AnimationName = "Ainm_Light",
      LuaObject = self,
      Callback = self._OnScoreActivationFinished,
      CallbackParams = {Index, Serial},
      AnimationParams = {
        StartAtTime = 0,
        NumLoopsToPlay = 1,
        PlayMode = 0,
        PlaybackSpeed = 1,
        RestoreState = false
      }
    })
  end)
  if not Success or true ~= Started then
    self.ScoreAnimations[Index] = nil
    self:_SetScoreStarAppearance(Index, true)
    self:_Record("\232\175\132\229\136\134\230\152\159\231\130\185\228\186\174\229\138\168\231\148\187\230\156\170\232\181\183\230\146\173\239\188\140\232\175\183\230\163\128\230\159\165\229\138\168\231\148\187\230\146\173\230\148\190\229\153\168\229\143\138\232\181\132\230\186\144\239\188\154" .. Index)
  end
end

function c_UMG_FireWorksViewTest_Main:_RefreshScoreLayout()
  local BP = self.WidgetBP
  if not (BP and BP.Panel_ScorePlot and BP.SizeBox_ScoreProgress) or not self.RuleState then
    return
  end
  local Width = BP.Panel_ScorePlot:GetCachedGeometry():GetLocalSize().X
  if type(Width) ~= "number" or Width ~= Width or Width < 0 or Width == math.huge then
    Width = 0
  end
  local Markers, Positions = self.RuleState.StarMarkers, {}
  for Index, Marker in ipairs(Markers) do
    Positions[Index] = Marker.Position
  end
  local Signature = tostring(Width) .. ":" .. table.concat(Positions, ":")
  if self.ScoreLayoutSignature == Signature then
    return
  end
  self.ScoreLayoutSignature = Signature
  local LastX, Lanes, LaneCount = {}, {}, 1
  for Index, Position in ipairs(Positions) do
    local X, Lane = Position * Width, 1
    while LastX[Lane] and X - LastX[Lane] < 104 do
      Lane = Lane + 1
    end
    LastX[Lane], Lanes[Index], LaneCount = X, Lane, math.max(LaneCount, Lane)
  end
  local TrackY = LaneCount * 84 + 8
  BP.SizeBox_ScoreProgress:SetHeightOverride(TrackY + 20)
  local ProgressSlot = BP.Progress_Stars.Slot
  ProgressSlot:SetPosition(UE.FVector2D(0, TrackY))
  ProgressSlot:SetSize(UE.FVector2D(0, 12))
  for Index, Position in ipairs(Positions) do
    local Anchor = UE.FAnchors()
    Anchor.Minimum, Anchor.Maximum = UE.FVector2D(Position, 0), UE.FVector2D(Position, 0)
    local MarkerSlot, TickSlot = BP["Panel_ScoreMarker_" .. Index].Slot, BP["ScoreTick_" .. Index].Slot
    MarkerSlot:SetAnchors(Anchor)
    MarkerSlot:SetPosition(UE.FVector2D(0, (Lanes[Index] - 1) * 84))
    TickSlot:SetAnchors(Anchor)
    TickSlot:SetPosition(UE.FVector2D(0, TrackY - 4))
  end
end

function c_UMG_FireWorksViewTest_Main:_RefreshScoreDisplay()
  local BP, State = self.WidgetBP, self.RuleState
  local Progress = BP and BP.Progress_Stars
  if Progress then
    Progress:SetPercent(State.StarProgress)
  end
  self.ScoreActive = self.ScoreActive or {}
  for Index, Marker in ipairs(State.StarMarkers) do
    local Label = BP and BP["Text_StarThreshold_" .. Index]
    if Label then
      Label:SetText((State.StarComparison == "Inclusive" and "\226\137\165 " or "> ") .. tostring(Marker.Threshold))
    end
    local Tick = BP and BP["ScoreTick_" .. Index]
    if Tick then
      Tick:SetBrushColor(Marker.ThresholdReached and UE.FLinearColor(0.93, 0.72, 0.3, 1) or UE.FLinearColor(0.42, 0.43, 0.48, 1))
    end
    if self:_GetScoreStar(Index) then
      local Previous = self.ScoreActive[Index]
      self.ScoreActive[Index] = Marker.Active
      if not Marker.Active then
        self:_StopScoreAnimation(Index)
      elseif not Previous and self.bSessionVisible and not self.bExitRequested and self.State == STATE_EDITING and not self.ModalMode and not self.ResultMode then
        self:_PlayScoreActivation(Index)
      elseif not self.ScoreAnimations[Index] then
        self:_SetScoreStarAppearance(Index, true)
      end
    end
  end
  self:_RefreshScoreLayout()
end

function c_UMG_FireWorksViewTest_Main:_RefreshAll()
  local View = self:_GetView()
  local Zoom = View and View:GetZoom() or 1.0
  local Tail = self:_CurrentTail() or self.StartCell
  local StateText = self.State == STATE_COMPLETED and "\229\136\182\228\189\156\229\174\140\230\136\144" or "\231\187\152\229\136\182\228\184\173"
  if nil ~= View then
    View:SetFocusVisible(self.State == STATE_EDITING and not self.AtEnd and nil == self.ModalMode and nil == self.ResultMode)
  end
  self:_SetText("Text_State", string.format("\229\137\169\228\189\153\228\189\147\229\138\155\239\188\154%d  \194\183  %s  \194\183  \233\162\132\228\188\176 %d \230\152\159", self.Energy, StateText, self.RuleState.Stars))
  self:_SetText("Text_EnergyDetail", string.format("\230\182\136\232\128\151 %d / \230\129\162\229\164\141 %d%s", self.EnergySpent, self.EnergyRecovered, 0 == self.RuleState.ThresholdStars and 1 == self.RuleState.Stars and " \194\183 \229\189\147\229\137\141\233\133\141\231\189\174\231\187\153\228\186\136\230\156\128\228\189\142 1 \230\152\159" or ""))
  self:_RefreshScoreDisplay()
  self:_SetText("Text_Feedback", string.format("\230\160\183\229\188\143\232\166\129\230\177\130  %d / %d", self.StyleCount, self.RequiredStyleCount))
  self:_SetText("Text_EventLog", self:_RequirementText())
  self:_RefreshStyleRequirements()
  local SpecialTotal = #self.RuleState.SpecialResults
  self:_SetVisible("Panel_SpecialRequirements", SpecialTotal > 0)
  self:_SetText("Text_SpecialTitle", SpecialTotal > 0 and string.format("\231\137\185\230\174\138\232\166\129\230\177\130  %d / %d", self.SpecialPassCount, SpecialTotal) or "")
  self:_SetText("Text_SpecialRequirements", self:_SpecialRequirementText())
  self:_SetText("Text_LatestEvent", self.Toast)
  self:_SetText("Text_ToolStatus", string.format("\229\156\176\229\155\190\229\128\141\231\142\135 %.2f\195\151  \194\183  \230\156\171\231\171\175\239\188\136%d\239\188\140%d\239\188\137  \194\183  \233\149\191\230\140\137\231\187\173\231\186\191\239\188\155\233\157\160\232\190\185\232\135\170\229\138\168\232\183\159\229\155\190\239\188\155\229\185\179\231\167\187\232\182\138\231\149\140\229\155\158\229\188\185", Zoom, Tail.X, Tail.Y))
  local Segment = self.Segments and self.Segments[1]
  self:_SetEnabled("Button_Clear", self.State == STATE_EDITING and nil ~= self.Segments and (#self.Segments > 1 or nil ~= Segment and #Segment > 1))
  self:_SetEnabled("Button_Craft", self.State == STATE_EDITING)
  if self.RouteComplete then
    self:_SetButtonColor("Button_Craft", 0.73, 0.52, 0.2, 1.0)
  else
    self:_SetButtonColor("Button_Craft", 0.45, 0.43, 0.39, 0.88)
  end
  self:_RefreshZoomControls()
  self:_RefreshHintControls()
  self:_RefreshRuleControls()
end

function c_UMG_FireWorksViewTest_Main:_HasRulesContent()
  local Rules = self.PresentationPolicy and self.PresentationPolicy.Rules
  return nil ~= Rules and nil ~= Rules.Content:find("%S")
end

function c_UMG_FireWorksViewTest_Main:_RefreshRuleControls()
  local HasContent = self:_HasRulesContent()
  self:_SetVisible("Button_Rules", HasContent)
  self:_SetEnabled("Button_Rules", HasContent and self.bSessionVisible == true and self.State == STATE_EDITING and not self.bExitRequested and not self.ModalMode and not self.ResultMode)
end

function c_UMG_FireWorksViewTest_Main:_OpenRules()
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode or self.ResultMode or not self:_HasRulesContent() then
    return false
  end
  local Popup = self.WidgetBP and self.WidgetBP.RulesPopup
  if not (Popup and Popup.TextBlock_Content and Popup.UMG_Popup_Top and Popup.UMG_Popup_Top.TextBlock_Title and Popup.ScrollBox_Text) or not Popup.ScrollBox_Text.SPScrollBox then
    self:_Record("\232\167\132\229\136\153\231\170\151\229\143\163\230\136\144\229\145\152\231\188\186\229\164\177\239\188\140\232\175\183\230\163\128\230\159\165\230\181\139\232\175\149 UMG \231\188\150\232\175\145\228\184\142\229\143\152\233\135\143\231\187\145\229\174\154")
    return false
  end
  local Rules = self.PresentationPolicy.Rules
  Popup.UMG_Popup_Top.TextBlock_Title:SetText(Rules.Title)
  Popup.TextBlock_Content:SetText(Rules.Content)
  Popup.ScrollBox_Text.SPScrollBox:ScrollToStart()
  self.ResultMode = "Rules"
  self:_SetVisible("Panel_Confirm", false)
  self:_SetVisible("Panel_Result", false)
  self:_SetVisible("Panel_ModalDimmer", true)
  self:_SetVisible("RulesPopup", true)
  self:_ApplyModalInputState()
  self:_RefreshAll()
  return true
end

function c_UMG_FireWorksViewTest_Main:_CloseRules()
  if not self.bSessionVisible or self.bExitRequested or self.ResultMode ~= "Rules" then
    return false
  end
  self:_CloseAllOverlays()
  self:_RefreshAll()
  return true
end

function c_UMG_FireWorksViewTest_Main:_Record(Text)
  self.Toast = tostring(Text)
  self.DebugLog[#self.DebugLog + 1] = self.Toast
  while #self.DebugLog > 12 do
    table.remove(self.DebugLog, 1)
  end
  _SP.Logger.Log(LOG_PREFIX .. " " .. self.Toast)
end

function c_UMG_FireWorksViewTest_Main:_CloseAllOverlays()
  self.ModalMode = nil
  self.ResultMode = nil
  self.PendingPortalPlan = nil
  self:_SetVisible("Panel_Confirm", false)
  self:_SetVisible("Panel_Result", false)
  self:_SetVisible("RulesPopup", false)
  self:_SetVisible("Panel_ModalDimmer", false)
  self:_ApplyModalInputState()
end

function c_UMG_FireWorksViewTest_Main:_ApplyModalInputState()
  local View = self:_GetView()
  local bCanEdit = self.bSessionVisible == true and self.State == STATE_EDITING and self.ModalMode == nil and nil == self.ResultMode and not self.bExitRequested
  if not bCanEdit and self.ReadyFeedbackPhase then
    self:_StopReadyFeedback()
  end
  if not bCanEdit then
    self:_StopScoreAnimations()
  end
  if nil ~= View then
    if not bCanEdit then
      View:ExitDragMode()
      self.bDrawing = false
      self.bPanning = false
    end
    View:SetIsEnabled(bCanEdit)
  end
end

function c_UMG_FireWorksViewTest_Main:_RequestBack()
  if not self.bSessionVisible or self.bExitRequested then
    return true
  end
  if self.ModalMode then
    self:BindEvent_Button_Cancel_OnClicked()
    return true
  end
  if self.ResultMode == "Rules" then
    return self:_CloseRules()
  end
  if self.ResultMode == "Details" or self.ResultMode == "Validation" then
    self:_CloseAllOverlays()
    self:_RefreshAll()
    return true
  end
  if self.State == STATE_COMPLETED then
    self:_Record("\231\187\147\231\174\151\233\128\128\229\135\186\231\154\132\231\135\131\230\148\190\233\149\156\229\164\180\228\186\164\230\142\165\229\176\154\230\156\170\230\142\165\229\133\165\239\188\155\229\183\178\230\143\144\228\186\164\231\187\147\230\158\156\228\191\157\230\140\129\228\184\141\229\143\152\239\188\140\229\143\175\233\135\141\230\150\176\230\140\145\230\136\152")
    self:_RefreshAll()
    return true
  end
  if self.PresentationPolicy.ExitConfirmation == "DirtyRoute" and #self.RulesModel:GetRoute() <= 1 then
    return self:_ExitUnsubmittedLevel()
  end
  self.ModalMode = "Exit"
  self:_SetText("Text_Confirm", self.PresentationPolicy.ExitConfirmText .. "\n\n\231\161\174\232\174\164\233\128\128\229\135\186 / \229\143\150\230\182\136\231\187\167\231\187\173  \194\183  \230\137\139\230\159\132 A \231\161\174\232\174\164\239\188\140B \229\143\150\230\182\136")
  self:_SetVisible("Panel_ModalDimmer", true)
  self:_SetVisible("Panel_Confirm", true)
  self:_SetVisible("Panel_Result", false)
  self:_ApplyModalInputState()
  self:_RefreshZoomControls()
  return true
end

function c_UMG_FireWorksViewTest_Main:_ExitUnsubmittedLevel()
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING then
    return false
  end
  self.bExitRequested = true
  assert(self.RulesModel:Reset())
  self.SubmittedResult, self.PendingPortalPlan = nil, nil
  self:_CloseAllOverlays()
  self:_RecalculateRouteState()
  self:_RebuildConnections()
  self:OnHide_ControllerBase()
  return true
end

function c_UMG_FireWorksViewTest_Main:OnExitKeyExecute()
  return self:_RequestBack()
end

function c_UMG_FireWorksViewTest_Main:OnExitBackToHud()
  return self:_RequestBack()
end

function c_UMG_FireWorksViewTest_Main:OnKeyHappened_UIManager(bPressed, Event)
  local Keys = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local Key, Phase = Event.InputLogicKey, Event.Phase
  if Key == Keys.LK_Look and self.ResultMode == "Rules" then
    if self.bSessionVisible and not self.bExitRequested and bPressed and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIUtil.SPScrollBoxNavigationHappened(self.WidgetBP.RulesPopup.ScrollBox_Text.SPScrollBox, Event.AxisValue)
    end
    return true
  end
  local Back = Key == Keys.LK_Key_Escape or Key == Keys.LK_Gamepad_B
  if Key == Keys.LK_Key_Mouse1 then
    return true
  end
  local Confirm = Key == Keys.LK_Gamepad_A
  if not Back and not Confirm then
    return false
  end
  if not self.bSessionVisible or self.bExitRequested then
    return true
  end
  self.InputCycles = self.InputCycles or {}
  local Active = self.InputCycles[Key]
  local HasConfirmTarget = self.ModalMode ~= nil or self.ResultMode == "Details" or self.ResultMode == "Validation" or self.ResultMode == "Rules"
  if Confirm and not Active and not HasConfirmTarget then
    return false
  end
  if Phase == UE.ESPUIInputPhase.Released or Phase == UE.ESPUIInputPhase.Cancelled then
    self.InputCycles[Key] = nil
  elseif bPressed and Phase == UE.ESPUIInputPhase.Began and not Event.bIsKeyRepeat and not Active then
    self.InputCycles[Key] = true
    if Back then
      self:_RequestBack()
    elseif self.ModalMode then
      self:BindEvent_Button_Confirm_OnClicked()
    else
      self:_CloseAllOverlays()
      self:_RefreshAll()
    end
  end
  return true
end

function c_UMG_FireWorksViewTest_Main:_RequestReset()
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  local Segment = self.Segments and self.Segments[1]
  if nil == Segment or 1 == #self.Segments and #Segment <= 1 then
    return
  end
  self.ModalMode = "Reset"
  self:_SetText("Text_Confirm", "\230\152\175\229\144\166\233\135\141\230\150\176\229\136\182\228\189\156\239\188\159\n\n\231\161\174\232\174\164\229\176\134\230\184\133\233\153\164\229\189\147\229\137\141\229\188\149\231\186\191\229\185\182\230\129\162\229\164\141\230\156\172\229\133\179\229\136\157\229\167\139\231\138\182\230\128\129\227\128\130\229\143\150\230\182\136\228\191\157\231\149\153\229\189\147\229\137\141\230\147\141\228\189\156\227\128\130")
  self:_SetVisible("Panel_ModalDimmer", true)
  self:_SetVisible("Panel_Confirm", true)
  self:_SetVisible("Panel_Result", false)
  self:_ApplyModalInputState()
end

function c_UMG_FireWorksViewTest_Main:_ResetRoute(Message)
  self:_StopReadyFeedback()
  self:_StopScoreAnimations()
  self.ScoreActive, self.ScoreLayoutSignature = {}, nil
  self.bObservedReady, self.bReadyPlayed = false, false
  local View = self:_GetView()
  if nil ~= View then
    View:ExitDragMode()
  end
  self.State = STATE_EDITING
  assert(self.RulesModel:Reset())
  self.HintSession:Redo()
  self.SubmittedResult, self.PendingPortalPlan = nil, nil
  self.bDrawing = false
  self.bPanning = false
  self:_CloseAllOverlays()
  self:_RecalculateRouteState()
  self:_RebuildRouteVisuals()
  if nil ~= View then
    View:SetFocusVisible(true)
    View:SetFocusTarget(self.StartCell.X, self.StartCell.Y, 0.0)
  end
  self:_Record(Message or "\232\183\175\231\186\191\229\183\178\233\135\141\229\129\154\239\188\140\232\175\183\228\187\142\232\181\183\231\130\185\233\135\141\230\150\176\229\188\128\229\167\139")
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_FocusTail(Duration)
  local View = self:_GetView()
  local Tail = self:_CurrentTail()
  if nil ~= View and nil ~= Tail then
    View:SetFocusTarget(Tail.X, Tail.Y, Duration or 0.08)
  end
end

function c_UMG_FireWorksViewTest_Main:_RejectStep(Reason)
  local View = self:_GetView()
  if nil ~= View then
    View:ExitDragMode()
  end
  self.bDrawing = false
  self:_Record(Reason)
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_TryStep(GridX, GridY)
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  local Result, Error = self.RulesModel:TryStep(GridX, GridY)
  if not Result then
    if Error.Code == "PortalConfirmRequired" then
      local Tail = self:_CurrentTail()
      self:_OpenPortalConfirm(Tail.X, Tail.Y)
      return
    end
    local Reasons = {
      OutOfBounds = "\229\183\178\229\136\176\232\190\190\229\156\176\229\155\190\232\190\185\231\149\140\239\188\140\230\151\160\230\179\149\231\187\167\231\187\173\232\191\158\231\186\191",
      NotAdjacent = "\229\143\170\232\131\189\230\178\191\228\184\138\228\184\139\229\183\166\229\143\179\231\155\184\233\130\187\231\189\145\230\160\188\231\187\152\229\136\182\239\188\140\228\184\141\232\131\189\230\150\156\229\144\145\232\191\158\231\186\191",
      Intersection = "\231\186\191\232\183\175\228\184\141\232\131\189\228\186\164\229\143\137\230\136\150\233\135\141\229\164\141\231\187\143\232\191\135\229\144\140\228\184\128\231\189\145\230\160\188",
      Blocked = "\229\137\141\230\150\185\230\152\175\231\166\129\230\173\162\229\140\186\239\188\140\230\151\160\230\179\149\231\187\167\231\187\173\232\191\158\231\186\191",
      Locked = "\233\148\129\229\140\186\229\176\154\230\156\170\232\167\163\233\148\129\239\188\140\232\175\183\229\133\136\231\187\143\232\191\135\229\175\185\229\186\148\233\146\165\229\140\153\229\140\186",
      DirectionIn = "\230\150\185\229\144\145\229\140\186\229\143\170\232\131\189\230\178\191\231\174\173\229\164\180\230\150\185\229\144\145\232\191\155\229\133\165",
      DirectionOut = "\230\150\185\229\144\145\229\140\186\229\143\170\232\131\189\230\178\191\231\174\173\229\164\180\230\150\185\229\144\145\231\166\187\229\188\128",
      PortalExitOccupied = "\228\188\160\233\128\129\229\135\186\229\143\163\229\183\178\232\162\171\231\186\191\232\183\175\229\141\160\231\148\168\239\188\140\230\151\160\230\179\149\229\174\140\230\136\144\228\188\160\233\128\129",
      PortalExitEntry = "\230\156\172\229\133\179\229\143\170\229\133\129\232\174\184\231\187\143\229\133\165\229\143\163\228\188\160\233\128\129\232\135\179\229\135\186\229\143\163",
      NoEnergy = "\229\137\169\228\189\153\228\189\147\229\138\155\228\184\186 0\239\188\140\230\151\160\230\179\149\231\187\167\231\187\173\232\191\158\231\186\191",
      InsufficientEnergy = "\229\137\169\228\189\153\228\189\147\229\138\155\228\184\141\232\182\179\239\188\140\230\151\160\230\179\149\231\187\167\231\187\173\232\191\158\231\186\191",
      EndStopped = "\230\156\172\229\133\179\231\187\136\231\130\185\228\184\141\229\133\129\232\174\184\229\144\145\229\164\150\231\187\173\231\186\191\239\188\140\232\175\183\229\155\158\230\146\164\232\176\131\230\149\180"
    }
    self:_RejectStep(Reasons[Error.Code] or "\232\167\132\229\136\153\230\139\146\231\187\157\239\188\154" .. Error.Code)
    return
  end
  self:_RecalculateRouteState()
  self:_RebuildRouteVisuals()
  local Point = self.CellData[_cellKey(GridX, GridY)]
  if Result.Kind == "Portal" then
    local View = self:_GetView()
    if View then
      View:SetFocusTarget(GridX, GridY, 0.0)
    end
    self:_FocusTail(0.28)
    if View then
      View:ExitDragMode()
    end
    self.bDrawing = false
    self:_Record("\228\188\160\233\128\129\229\174\140\230\136\144\239\188\154\231\187\132 " .. Point.PairId .. "\239\188\140\232\175\183\228\187\142\229\135\186\229\143\163\231\187\167\231\187\173\231\187\152\229\136\182")
  else
    self:_FocusTail(Result.Kind == "Undo" and 0.05 or 0.06)
    if Result.Kind == "Undo" then
      self:_Record("\230\178\191\229\142\159\232\183\175\230\146\164\229\155\158\228\184\128\230\160\188")
    elseif Point and Point.Type == TYPE_REWARD then
      self:_Record("\231\187\143\232\191\135\229\165\150\229\138\177\229\140\186\239\188\154\233\162\157\229\164\150\228\189\147\229\138\155 +2")
    elseif Point and Point.Type == TYPE_COST then
      self:_Record("\231\187\143\232\191\135\230\182\136\232\128\151\229\140\186\239\188\154\233\162\157\229\164\150\228\189\147\229\138\155 -2")
    elseif Point and Point.Type == TYPE_KEY then
      self:_Record("\229\183\178\229\143\150\229\190\151\233\146\165\229\140\153 " .. Point.PairId .. "\239\188\140\229\175\185\229\186\148\233\148\129\229\140\186\229\183\178\232\167\163\233\148\129")
    elseif Point then
      self:_Record("\229\183\178\230\191\128\230\180\187\239\188\154" .. tostring(Point.Name or Point.Id))
    else
      self:_Record(string.format("\231\186\191\232\183\175\229\187\182\228\188\184\232\135\179\239\188\136%d\239\188\140%d\239\188\137", GridX, GridY))
    end
  end
  if self.AtEnd then
    local View = self:_GetView()
    if View then
      View:ExitDragMode()
    end
    self.bDrawing = false
    self:_Record(self.RouteComplete and "\231\187\136\231\130\185\229\183\178\230\191\128\230\180\187\239\188\140\229\133\168\233\131\168\232\166\129\230\177\130\232\190\190\230\136\144\239\188\140\229\143\175\228\187\165\229\174\140\230\136\144\229\136\182\228\189\156" or "\229\183\178\230\138\181\232\190\190\231\187\136\231\130\185\239\188\140\228\189\134\228\187\141\230\156\137\230\156\170\229\174\140\230\136\144\232\166\129\230\177\130\239\188\155\229\143\175\229\143\141\229\144\145\230\146\164\229\155\158\229\144\142\232\176\131\230\149\180\232\183\175\231\186\191")
  end
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_OpenPortalConfirm(GridX, GridY)
  if self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  if nil == GridX then
    local Route = self.RulesModel:GetRoute()
    for Index = #Route, 2, -1 do
      local Point = self.CellData[_cellKey(Route[Index].X, Route[Index].Y)]
      if Point and Point.Type == TYPE_PORTAL_IN then
        GridX, GridY = Point.X, Point.Y
        break
      end
    end
  end
  local Plan = self.RulesModel:PlanPortalUndo(GridX, GridY)
  if not Plan then
    return
  end
  local View = self:_GetView()
  if View then
    View:ExitDragMode()
  end
  self.bDrawing, self.ModalMode, self.PendingPortalPlan = false, "PortalUndo", Plan
  self:_SetText("Text_Confirm", "\230\146\164\233\148\128\228\188\160\233\128\129\229\140\186\232\191\158\230\142\165\n\n\230\152\175\229\144\166\230\146\164\233\148\128\228\188\160\233\128\129\229\140\186 " .. Plan.PairId .. " \231\154\132\232\191\158\230\142\165\239\188\159\n\231\161\174\232\174\164\229\144\142\231\167\187\233\153\164\232\175\165\229\133\165\229\143\163\227\128\129\229\175\185\229\186\148\229\135\186\229\143\163\229\143\138\229\133\168\233\131\168\229\144\142\231\187\173\232\183\175\229\190\132\239\188\140\228\187\133\228\191\157\231\149\153\232\135\179\229\133\165\229\143\163\229\137\141\228\184\128\230\160\188\227\128\130\n\229\143\150\230\182\136\228\184\141\228\188\154\228\191\174\230\148\185\229\189\147\229\137\141\231\186\191\232\183\175\227\128\130")
  self:_SetVisible("Panel_ModalDimmer", true)
  self:_SetVisible("Panel_Confirm", true)
  self:_SetVisible("Panel_Result", false)
  self:_ApplyModalInputState()
  return true
end

function c_UMG_FireWorksViewTest_Main:_CloseConfirm()
  self.ModalMode = nil
  self.PendingPortalPlan = nil
  self:_SetVisible("Panel_Confirm", false)
  self:_SetVisible("Panel_ModalDimmer", false)
  self:_ApplyModalInputState()
end

function c_UMG_FireWorksViewTest_Main:_ConfirmPortal()
  if self.ModalMode ~= "PortalUndo" then
    return
  end
  local Plan = self.PendingPortalPlan
  local Result, Error = self.RulesModel:ConfirmPortalUndo(Plan)
  self:_CloseConfirm()
  self:_RecalculateRouteState()
  self:_RebuildRouteVisuals()
  self:_FocusTail(0.16)
  self:_Record(Result and "\229\183\178\230\146\164\233\148\128\228\188\160\233\128\129\229\140\186 " .. Plan.PairId .. " \229\143\138\229\144\142\231\187\173\232\183\175\229\190\132" or "\230\146\164\233\148\128\230\156\170\230\137\167\232\161\140\239\188\154" .. Error.Code)
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_CancelPortal()
  self:_CloseConfirm()
  self:_Record("\229\183\178\229\143\150\230\182\136\230\146\164\233\148\128\239\188\140\228\188\160\233\128\129\229\140\186\232\191\158\230\142\165\228\191\157\230\140\129\228\184\141\229\143\152")
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_ValidationText()
  local Lines = {}
  if not self.AtEnd then
    Lines[#Lines + 1] = "\226\128\162 \231\186\191\232\183\175\229\176\154\230\156\170\230\138\181\232\190\190\229\143\179\228\184\138\232\167\146\231\187\136\231\130\185"
  end
  if self.StyleCount < self.RequiredStyleCount then
    Lines[#Lines + 1] = string.format("\226\128\162 \230\160\183\229\188\143\231\130\185\229\176\154\230\156\170\233\155\134\233\189\144\239\188\136%d/%d\239\188\137", self.StyleCount, self.RequiredStyleCount)
  end
  for _, Requirement in ipairs(self:_GetRequirements()) do
    if not Requirement.Pass then
      Lines[#Lines + 1] = "\226\128\162 " .. Requirement.Label
    end
  end
  if 0 == #Lines then
    Lines[1] = "\226\128\162 \229\133\168\233\131\168\230\157\161\228\187\182\229\183\178\230\187\161\232\182\179"
  end
  return table.concat(Lines, "\n")
end

function c_UMG_FireWorksViewTest_Main:_OpenResult(Mode, Text)
  self.ModalMode = nil
  self.ResultMode = Mode
  self:_SetText("Text_Result", Text)
  self:_SetVisible("Panel_ModalDimmer", true)
  self:_SetVisible("Panel_Confirm", false)
  self:_SetVisible("Panel_Result", true)
  self:_ApplyModalInputState()
end

function c_UMG_FireWorksViewTest_Main:_OpenPointDetails(Point)
  local Key = _cellKey(Point.X, Point.Y)
  local bActivated = self.Visited[Key] == true
  if Point.Type == TYPE_END then
    bActivated = self.AtEnd
  elseif Point.Type == TYPE_LOCK then
    bActivated = true == self.KeysByPair[Point.PairId] or bActivated
  end
  local State = bActivated and "\229\183\178\230\191\128\230\180\187" or "\230\156\170\230\191\128\230\180\187"
  self:_OpenResult("Details", string.format("%s\n\n%s\n\n\229\157\144\230\160\135\239\188\154\239\188\136%d\239\188\140%d\239\188\137\n\229\189\147\229\137\141\231\138\182\230\128\129\239\188\154%s\n\n\231\159\173\230\140\137\231\169\186\231\153\189\229\140\186\229\159\159\228\184\141\228\188\154\228\191\174\230\148\185\231\186\191\232\183\175\239\188\155\233\149\191\230\140\137\231\186\191\232\183\175\230\156\171\231\171\175\230\137\141\228\188\154\231\187\167\231\187\173\231\187\152\229\136\182\227\128\130", Point.Name or Point.Id, Point.Desc or Point.Type, Point.X, Point.Y, State))
end

function c_UMG_FireWorksViewTest_Main:_RequestCraft()
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  self:_RecalculateRouteState()
  if not self.RuleState.AllStyles or not self.RuleState.AllSpecials then
    self:_Record("\232\175\183\229\133\136\229\174\140\230\136\144\229\133\168\233\131\168\229\136\182\228\189\156\232\166\129\230\177\130")
    self:_RefreshAll()
    return
  end
  if not self.AtEnd then
    self:_Record("\232\175\183\229\133\136\229\176\134\229\188\149\231\186\191\232\191\158\230\142\165\232\135\179\231\187\136\231\130\185")
    self:_RefreshAll()
    return
  end
  if not self.RouteComplete then
    self:_Record("\229\137\169\228\189\153\228\189\147\229\138\155\229\176\154\230\156\170\232\190\190\229\136\176\230\156\172\229\133\179\233\128\154\229\133\179\230\152\159\231\186\167\233\151\168\230\167\155")
    self:_RefreshAll()
    return
  end
  self:_ConfirmCraft()
end

function c_UMG_FireWorksViewTest_Main:_ConfirmCraft()
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  local Result, Error = self.RulesModel:Submit()
  if not Result then
    self:_Record("\229\136\182\228\189\156\230\143\144\228\186\164\230\156\170\233\128\154\232\191\135\239\188\154" .. Error.Code)
    self:_RefreshAll()
    return
  end
  self.SubmittedResult, self.State = Result, STATE_COMPLETED
  local View = self:_GetView()
  if View then
    View:ExitDragMode()
    View:SetFocusVisible(false)
  end
  self:_RecalculateRouteState()
  self:_RefreshElementStates()
  self:_Record("\231\131\159\232\138\177\229\136\182\228\189\156\229\174\140\230\136\144\239\188\140\231\187\147\231\174\151\229\183\178\233\148\129\229\174\154\239\188\140\233\135\141\229\164\141\231\161\174\232\174\164\228\184\141\228\188\154\229\134\141\230\172\161\230\137\167\232\161\140")
  self:_OpenResult("Completed", string.format("\231\131\159\232\138\177\229\136\182\228\189\156\229\174\140\230\136\144\n\n\230\160\183\229\188\143\232\166\129\230\177\130\239\188\154%d/%d\239\188\155\231\137\185\230\174\138\232\166\129\230\177\130\239\188\154%d/%d\n\229\137\169\228\189\153\228\189\147\229\138\155\239\188\154%d\239\188\155\230\156\172\230\172\161\230\152\159\231\186\167\239\188\154%d\n\230\182\136\232\128\151\239\188\154%d\239\188\155\230\129\162\229\164\141\239\188\154%d\n\n\233\135\141\230\150\176\230\140\145\230\136\152\229\176\134\229\136\155\229\187\186\230\156\172\229\133\179\231\154\132\230\150\176\228\184\128\230\172\161\229\176\157\232\175\149\227\128\130", self.StyleCount, self.RequiredStyleCount, self.SpecialPassCount, #self.LevelConfig.SpecialRequirements, Result.Energy, Result.Stars, self.EnergySpent, self.EnergyRecovered))
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_UndoOneStep()
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  local Result, Error = self.RulesModel:Undo()
  if not Result then
    if Error.Code == "PortalConfirmRequired" then
      local Tail = self:_CurrentTail()
      self:_OpenPortalConfirm(Tail.X, Tail.Y)
    else
      self:_Record("\230\151\160\230\179\149\230\146\164\229\155\158\239\188\154" .. Error.Code)
      self:_RefreshAll()
    end
    return
  end
  self:_RecalculateRouteState()
  self:_RebuildRouteVisuals()
  self:_FocusTail(0.08)
  self:_Record("\229\183\178\233\128\128\229\155\158\228\184\128\230\173\165")
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_LoadAutoSolution(Message)
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return false
  end
  local Result, Error = self.RulesModel:LoadRoute(self.LevelConfig.FallbackPath, true)
  if not Result then
    self:_Record("\231\173\148\230\161\136\230\156\170\232\189\189\229\133\165\239\188\154" .. Error.Code)
    self:_RefreshAll()
    return false
  end
  self:_RecalculateRouteState()
  self:_RebuildRouteVisuals()
  self:_FocusTail(0.18)
  self:_Record(Message or "\230\181\139\232\175\149\229\183\165\229\133\183\239\188\154\229\183\178\230\160\161\233\170\140\229\185\182\232\189\189\229\133\165\230\156\172\229\133\179\231\173\148\230\161\136")
  self:_RefreshAll()
  return true
end

function c_UMG_FireWorksViewTest_Main:_RunLogicChecks()
  local bLoaded, Suite = pcall(require, "Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/Tests/FireWorksViewControllerTests")
  if not bLoaded then
    self:_Record("Controller \229\155\158\229\189\146\231\148\168\228\190\139\229\138\160\232\189\189\229\164\177\232\180\165\239\188\154" .. tostring(Suite))
    self:_RefreshAll()
    return
  end
  local Checks = Suite.Run(c_UMG_FireWorksViewTest_Main)
  local bRulesLoaded, RulesSuite = pcall(require, "Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/Tests/FireWorksPuzzleRulesTests")
  if bRulesLoaded then
    for _, Check in ipairs(RulesSuite.Run()) do
      Checks[#Checks + 1] = Check
    end
  else
    Checks[#Checks + 1] = {
      Name = "\232\167\132\229\136\153\231\148\168\228\190\139\229\138\160\232\189\189",
      Pass = false,
      Error = tostring(RulesSuite)
    }
  end
  local bHintLoaded, HintSuite = pcall(require, "Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/Tests/FireWorksPuzzleHintTests")
  if bHintLoaded then
    for _, Check in ipairs(HintSuite.Run()) do
      Checks[#Checks + 1] = Check
    end
  else
    Checks[#Checks + 1] = {
      Name = "\228\191\157\229\186\149\231\148\168\228\190\139\229\138\160\232\189\189",
      Pass = false,
      Error = tostring(HintSuite)
    }
  end
  local View = self:_GetView()
  local MinZoom = View and View:GetEffectiveMinZoom() or 0
  local CurrentZoom = View and View:GetZoom() or 0
  Checks[#Checks + 1] = {
    Name = "\229\189\147\229\137\141\229\133\171\228\184\170\229\188\186\231\177\187\229\158\139\229\167\148\230\137\152\230\151\160\233\135\141\229\164\141\231\187\145\229\174\154",
    Pass = 8 == #self.DelegateHandles
  }
  Checks[#Checks + 1] = {
    Name = "\229\189\147\229\137\141\232\167\134\229\155\190\233\133\141\231\189\174\231\188\169\230\148\190\228\184\139\233\153\144",
    Pass = nil ~= View and MinZoom <= CurrentZoom + 0.001
  }
  local PassCount = 0
  local Lines = {}
  for _, Check in ipairs(Checks) do
    if Check.Pass then
      PassCount = PassCount + 1
    end
    local Line = string.format("%s %s%s", Check.Pass and "\226\156\147" or "\226\156\149", Check.Name, Check.Error and "\239\188\154" .. Check.Error or "")
    _SP.Logger.Log(LOG_PREFIX .. " \229\155\158\229\189\146 " .. Line)
    if not Check.Pass then
      Lines[#Lines + 1] = Line
    end
  end
  self:_SetText("Text_TestChecklist", string.format("\232\167\132\229\136\153/Controller \229\155\158\229\189\146\228\184\142\229\189\147\229\137\141\232\167\134\229\155\190\230\163\128\230\159\165 %d/%d\n%s\n\228\184\141\229\140\133\229\144\171\231\156\159\229\174\158 UMG\227\128\129\232\190\147\229\133\165\227\128\129\229\138\168\230\149\136\229\146\140\229\133\168\233\135\143\233\156\128\230\177\130\233\170\140\230\148\182\227\128\130", PassCount, #Checks, #Lines > 0 and table.concat(Lines, "\n") or "\229\133\168\233\131\168\233\128\154\232\191\135\239\188\155\229\189\147\229\137\141\232\183\175\231\186\191\230\156\170\232\162\171\228\191\174\230\148\185\227\128\130\229\174\140\230\149\180\230\152\142\231\187\134\232\167\129\230\151\165\229\191\151\227\128\130"))
  self:_Record(string.format("Controller \229\155\158\229\189\146\228\184\142\232\167\134\229\155\190\230\163\128\230\159\165\239\188\154%d/%d\239\188\155\230\156\170\228\191\174\230\148\185\229\189\147\229\137\141\232\183\175\231\186\191", PassCount, #Checks))
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Back_OnClicked()
  self:_RequestBack()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Rules_OnClicked()
  self:_OpenRules()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:_CloseRules()
end

function c_UMG_FireWorksViewTest_Main:_OnRulesCloseClicked(DelegateID)
  self:_CloseRules()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Clear_OnClicked()
  self:_RequestReset()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Craft_OnClicked()
  self:_RequestCraft()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Confirm_OnClicked()
  if not self.bSessionVisible or self.bExitRequested then
    return
  end
  if self.ModalMode == "PortalUndo" then
    self:_ConfirmPortal()
  elseif self.ModalMode == "Reset" then
    self:_ResetRoute("\232\183\175\231\186\191\229\183\178\233\135\141\229\129\154\239\188\140\232\175\183\228\187\142\232\181\183\231\130\185\233\135\141\230\150\176\229\188\128\229\167\139")
  elseif self.ModalMode == "Exit" then
    self:_ExitUnsubmittedLevel()
  end
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Cancel_OnClicked()
  if not self.bSessionVisible or self.bExitRequested or not self.ModalMode then
    return
  end
  if self.ModalMode == "PortalUndo" then
    self:_CancelPortal()
  else
    self:_CloseConfirm()
    self:_Record("\229\183\178\229\143\150\230\182\136\230\147\141\228\189\156\239\188\140\229\189\147\229\137\141\231\186\191\232\183\175\228\191\157\230\140\129\228\184\141\229\143\152")
    self:_RefreshAll()
  end
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_NextCraft_OnClicked()
  if not self.bSessionVisible or self.bExitRequested then
    return
  end
  local Mode = self.ResultMode
  self.ResultMode = nil
  self:_SetVisible("Panel_Result", false)
  self:_SetVisible("Panel_ModalDimmer", false)
  self:_ApplyModalInputState()
  if "Completed" == Mode then
    self.HintSession:Rechallenge()
    self.HintVisualTime = 0
    if not self.HintSession:GetState().RouteVisible then
      self:_ClearHintVisuals()
    end
    self:_ResetRoute("\230\150\176\228\184\128\232\189\174\229\183\178\229\188\128\229\167\139\239\188\140\232\175\183\228\187\142\232\181\183\231\130\185\231\187\152\229\136\182")
  else
    self:_RefreshAll()
  end
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Panel_ModalDimmer_OnClicked()
  if not self.bSessionVisible or self.bExitRequested then
    return
  end
  if self.ResultMode == "Rules" then
    self:_CloseRules()
    return
  end
  if self.ResultMode == "Details" or self.ResultMode == "Validation" then
    self.ResultMode = nil
    self:_SetVisible("Panel_Result", false)
    self:_SetVisible("Panel_ModalDimmer", false)
    self:_ApplyModalInputState()
    self:_Record("\229\183\178\231\130\185\229\135\187\231\169\186\231\153\189\229\164\132\229\133\179\233\151\173\232\175\180\230\152\142")
    self:_RefreshAll()
  end
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_ZoomIn_OnClicked()
  self:_ChangeZoomProgress(0.1)
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_ZoomOut_OnClicked()
  self:_ChangeZoomProgress(-0.1)
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Fit_OnClicked()
  if self:_SetZoomProgress(0) then
    self:_Record("\231\188\169\230\148\190\232\191\155\229\186\166\229\155\158\229\136\176 0%\239\188\155\231\189\145\230\160\188\229\176\186\229\175\184\228\184\186 100% \230\151\182\231\154\132 0.7 \229\128\141")
  end
end

function c_UMG_FireWorksViewTest_Main:_SetZoomProgress(Value)
  if not self.bSessionVisible or self.State ~= STATE_EDITING or self.ModalMode or self.ResultMode or self.bNativeViewUnavailable or type(Value) ~= "number" or Value ~= Value then
    return false
  end
  local View = self:_GetView()
  if not View then
    return false
  end
  local Success = pcall(function()
    View:SetZoomProgress(math.max(0, math.min(1, Value)), self:_GetViewCenter())
  end)
  if not Success then
    self.bNativeViewUnavailable = true
  end
  self:_RefreshZoomControls()
  return Success
end

function c_UMG_FireWorksViewTest_Main:_ChangeZoomProgress(Delta)
  local View = self:_GetView()
  if not View or self.bNativeViewUnavailable then
    return
  end
  local Success, Progress = pcall(function()
    return View:GetZoomProgress()
  end)
  if Success then
    self:_SetZoomProgress(Progress + Delta)
  end
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Slider_Zoom_OnValueChanged(Value)
  if self.bSyncingZoom then
    return
  end
  self:_SetZoomProgress(Value)
  self:_RefreshZoomControls()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Slider_Zoom_OnMouseCaptureBegin()
  local View = self:_GetView()
  if View then
    View:ExitDragMode()
  end
  self.bDrawing, self.bPanning = false, false
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Slider_Zoom_OnMouseCaptureEnd()
  self:_RefreshZoomControls()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Slider_Zoom_OnControllerCaptureBegin()
  self:BindEvent_Slider_Zoom_OnMouseCaptureBegin()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Slider_Zoom_OnControllerCaptureEnd()
  self:_RefreshZoomControls()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_FocusApply_OnClicked()
  self.bToolsVisible = not self.bToolsVisible
  self:_RefreshToolVisibility()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_LoadBroken_OnClicked()
  if self.State ~= STATE_EDITING or self.ModalMode or self.ResultMode then
    return
  end
  local View = self:_GetView()
  local Entrance
  for _, Point in ipairs(self.LevelConfig.Cells) do
    if Point.Type == TYPE_PORTAL_IN then
      Entrance = Point
      break
    end
  end
  if nil ~= View and nil ~= Entrance then
    View:SetMoveTarget(Entrance.X, Entrance.Y, 0.2)
    View:SetFocusTarget(Entrance.X, Entrance.Y, 0.2)
    self:_Record("\230\181\139\232\175\149\229\183\165\229\133\183\239\188\154\229\183\178\229\174\154\228\189\141\228\188\160\233\128\129\229\133\165\229\143\163 " .. Entrance.PairId)
    self:_RefreshAll()
  end
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Repair_OnClicked()
  self:_LoadAutoSolution()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Hint_OnClicked()
  self:_ShowHint()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Undo_OnClicked()
  self:_UndoOneStep()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_Redo_OnClicked()
  self:_RequestReset()
end

function c_UMG_FireWorksViewTest_Main:BindEvent_Button_RunChecks_OnClicked()
  self:_RunLogicChecks()
end

function c_UMG_FireWorksViewTest_Main:_OnSelected(DelegateID, GridX, GridY)
  if not self.bSessionVisible or self.bExitRequested or self.ModalMode ~= nil or nil ~= self.ResultMode then
    return
  end
  local Point = self.CellData[_cellKey(GridX, GridY)]
  if nil ~= Point then
    self:_OpenPointDetails(Point)
  end
end

function c_UMG_FireWorksViewTest_Main:_OnDragModeRequested(DelegateID, GridX, GridY, bFromLongPress)
  local View = self:_GetView()
  if nil == View then
    return
  end
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or nil ~= self.ModalMode or nil ~= self.ResultMode then
    View:ExitDragMode()
    return
  end
  local Tail = self:_CurrentTail()
  local Point = self.CellData[_cellKey(GridX, GridY)]
  local bPortalPoint = nil ~= Point and (Point.Type == TYPE_PORTAL_IN or Point.Type == TYPE_PORTAL_OUT)
  local bExitIsCurrentTail = nil ~= Point and Point.Type == TYPE_PORTAL_OUT and nil ~= Tail and Tail.X == GridX and Tail.Y == GridY
  if bFromLongPress and bPortalPoint and self.RuleState.PortalPairs[Point.PairId] and not bExitIsCurrentTail and self:_OpenPortalConfirm(GridX, GridY) then
    self:_Record("\233\149\191\230\140\137\229\183\178\229\187\186\231\171\139\231\154\132\228\188\160\233\128\129\231\130\185\239\188\154\231\173\137\229\190\133\231\161\174\232\174\164\230\152\175\229\144\166\230\146\164\233\148\128")
    self:_RefreshAll()
    return
  end
  if nil ~= Tail and Tail.X == GridX and Tail.Y == GridY and bFromLongPress then
    self.bDrawing = true
    self.bPanning = false
    View:EnterDragMode(true)
    self:_Record(string.format("\229\188\128\229\167\139\228\187\142\231\186\191\232\183\175\230\156\171\231\171\175\239\188\136%d\239\188\140%d\239\188\137\231\187\167\231\187\173\231\187\152\229\136\182", GridX, GridY))
  else
    self.bDrawing = false
    self.bPanning = true
    View:EnterDragMode(false)
    self:_Record("\230\156\170\230\187\161\232\182\179\230\156\171\231\171\175\233\149\191\230\140\137\230\157\161\228\187\182\239\188\154\232\191\155\229\133\165\229\156\176\229\155\190\229\185\179\231\167\187")
  end
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_OnDragEnded(DelegateID, bInterrupted)
  if not self.bSessionVisible or self.bExitRequested then
    self.bDrawing, self.bPanning = false, false
    return
  end
  if self.bDrawing then
    self:_Record("\230\156\172\230\172\161\231\187\152\229\136\182\231\187\147\230\157\159\239\188\155\228\184\173\230\150\173=" .. tostring(bInterrupted))
  elseif self.bPanning then
    self:_Record("\229\156\176\229\155\190\229\185\179\231\167\187\231\187\147\230\157\159")
  end
  self.bDrawing = false
  self.bPanning = false
  self:_RefreshZoomControls()
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_OnConnectionDragReached(DelegateID, GridX, GridY)
  if self.bDrawing then
    self:_TryStep(GridX, GridY)
  end
end

function c_UMG_FireWorksViewTest_Main:_OnMouseWheelInput(DelegateID, WheelDelta, LocalX, LocalY)
  if not self.bSessionVisible or self.bExitRequested or self.State ~= STATE_EDITING or self.ModalMode or self.ResultMode then
    return
  end
  local View = self:_GetView()
  if nil ~= View then
    local Factor = math.max(0.7, math.min(1.35, 1.0 + WheelDelta * VIEW_WHEEL_ZOOM_SPEED))
    View:SetZoomTarget(View:GetZoom() * Factor, 0.1, UE.FVector2D(LocalX, LocalY))
  end
end

function c_UMG_FireWorksViewTest_Main:_OnTouchPinchInput(DelegateID, DistanceDelta, LocalX, LocalY)
  if not self.bSessionVisible or self.bExitRequested then
    return
  end
  self.Toast = string.format("\229\143\140\230\140\135\231\188\169\230\148\190\239\188\154\228\184\173\229\191\131\239\188\136%.0f\239\188\140%.0f\239\188\137", LocalX, LocalY)
  self:_RefreshZoomControls()
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_OnMoveLerpCompleted(DelegateID, bInterrupted)
  if not self.bSessionVisible or self.bExitRequested then
    return
  end
  self:_RefreshZoomControls()
  self:_RefreshAll()
end

function c_UMG_FireWorksViewTest_Main:_OnZoomLerpCompleted(DelegateID, bInterrupted)
  if not self.bSessionVisible or self.bExitRequested then
    return
  end
  local View = self:_GetView()
  if nil ~= View and not bInterrupted then
    local EffectiveMin = View:GetEffectiveMinZoom()
    if math.abs(View:GetZoom() - EffectiveMin) <= 0.002 then
      self.Toast = "\229\183\178\229\136\176\232\190\190\231\188\169\230\148\190\232\191\155\229\186\166 0%\239\188\155\229\156\176\229\155\190\229\128\141\231\142\135\228\184\142\231\153\190\229\136\134\230\175\148\232\191\155\229\186\166\228\184\141\230\152\175\229\144\140\228\184\128\230\149\176\229\128\188"
    end
  end
  self:_RefreshZoomControls()
  self:_RefreshAll()
end

return c_UMG_FireWorksViewTest_Main
