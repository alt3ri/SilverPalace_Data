local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3VisualStateTests = {}

local function CheckControllerIntentCleanup(Board)
  local ControllerPath = Match3ModulePath .. "Controller/c_UMG_Match3GameTest_Main"
  local PreviousProject = _SP
  local PreviousController = package.loaded[ControllerPath]
  if not PreviousProject or not PreviousProject.MakeClass then
    local OfflineProject = {
      Logger = PreviousProject and PreviousProject.Logger
    }
    
    function OfflineProject.MakeClass()
      local ControllerDefinition = {}
      return ControllerDefinition
    end
    
    _SP = OfflineProject
  end
  local bLoaded, ControllerDefinition = Match3Failure.Try(require, ControllerPath)
  _SP = PreviousProject
  package.loaded[ControllerPath] = PreviousController
  if not bLoaded then
    return Match3Failure.Reject(ControllerDefinition)
  end
  local NativeBoundary = {}
  
  function NativeBoundary:SetVisualContext(Selected, Hints, bSuspended, Mode)
    self.LastContext = {
      Selected = Selected,
      Hints = Hints,
      bSuspended = bSuspended,
      Mode = Mode
    }
  end
  
  function NativeBoundary:DescribeCellVisuals()
    return "\231\166\187\231\186\191\230\132\143\229\155\190\232\190\185\231\149\140\239\188\154\228\184\141\233\135\135\230\160\183UMG"
  end
  
  local Controller = setmetatable({
    Session = {board = Board},
    Native = NativeBoundary,
    Mode = 2,
    Selected = {r = 1, c = 2},
    HintedCells = {
      {r = 1, c = 2}
    },
    PendingItem = "Hammer"
  }, {__index = ControllerDefinition})
  
  function Controller:_Text(Name, Value)
    self.LastTextName, self.LastText = Name, Value
  end
  
  function Controller:_Log(Message)
    self.LastMessage = Message
  end
  
  Controller:_SyncVisualContext()
  if NativeBoundary.LastContext.Selected ~= nil then
    return Match3Failure.Reject("\230\163\128\230\159\165\229\176\154\230\156\170\233\128\137\228\184\173\230\151\182\228\184\141\232\131\189\229\155\158\233\128\128\229\136\176\230\153\174\233\128\154\228\186\164\230\141\162\232\181\183\231\130\185")
  end
  Controller:_NativeEvent({
    kind = "cell",
    r = 1,
    c = 1
  })
  Match3Harness.Eq(NativeBoundary.LastContext.Selected, {r = 1, c = 1}, "\230\163\128\230\159\165\231\130\185\229\135\187\229\191\133\233\161\187\229\144\140\230\173\165\231\156\159\229\174\158\230\163\128\230\159\165\233\128\137\228\184\173")
  Match3Harness.Eq(Controller.Selected, {r = 1, c = 2}, "\230\163\128\230\159\165\233\128\137\228\184\173\228\184\142\230\153\174\233\128\154\228\186\164\230\141\162\232\181\183\231\130\185\233\154\148\231\166\187")
  if nil ~= NativeBoundary.LastContext.Hints or NativeBoundary.LastContext.Mode ~= "Inspect" then
    return Match3Failure.Reject("Tests/Match3VisualStateTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Controller.LastTextName ~= "Text_Diagnostics" then
    return Match3Failure.Reject("Tests/Match3VisualStateTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Controller.HintedCells = {
    {r = 1, c = 2}
  }
  Controller:_NativeEvent({kind = "cancelled"})
  if Controller.Selected ~= nil or nil ~= Controller.InspectedCell or Controller.HintedCells ~= nil then
    return Match3Failure.Reject("Tests/Match3VisualStateTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if NativeBoundary.LastContext.Selected ~= nil or nil ~= NativeBoundary.LastContext.Hints then
    return Match3Failure.Reject("\229\143\150\230\182\136\229\144\142\228\184\141\232\131\189\230\138\138\230\151\167\230\143\144\231\164\186\229\155\158\229\161\171\229\142\159\231\148\159")
  end
  if Controller.PendingItem ~= "Hammer" then
    return Match3Failure.Reject("\229\143\150\230\182\136\230\140\135\233\146\136\228\184\141\230\137\163\233\129\147\229\133\183\239\188\140\228\185\159\228\184\141\230\147\133\232\135\170\229\143\150\230\182\136\229\183\178\233\128\137\230\139\169\231\154\132\233\129\147\229\133\183")
  end
end

function Match3VisualStateTests.Run(Catalog)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Cage", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {hole = true},
    {
      content = Match3Harness.Animal(2, "LineV")
    }
  })
  local Before = Match3Util.Encode(Board)
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Board, nil, nil, Config, "states", 0)
  local ByEntity, CellCount = {}, 0
  for _, Node in ipairs(Plan.nodes) do
    if Node.bCellFeedback then
      CellCount = CellCount + 1
      if 2 == Node.cell[1] then
        return Match3Failure.Reject("\231\169\186\230\180\158\228\184\141\232\131\189\231\148\159\230\136\144\229\186\149\230\157\191/\229\145\189\228\184\173\229\140\186")
      end
      if Node.styleSource ~= "VisualStateBindings.Cell" then
        return Match3Failure.Reject("Tests/Match3VisualStateTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    else
      ByEntity[Node.entityId] = Node
    end
  end
  Match3Harness.Eq(CellCount, 3)
  local Animal = ByEntity[Board.cells[1].content.id]
  local Cage = ByEntity[Board.cells[1].cover.id]
  if not Animal.bVisualLocked or Animal.bPointerTarget or not not Animal.bDraggable then
    return Match3Failure.Reject("\231\137\162\231\172\188\229\134\133\229\138\168\231\137\169\230\152\190\229\188\143\233\148\129\229\174\154\239\188\140\228\184\141\229\147\141\229\186\148\232\166\134\231\155\150\229\177\130\230\130\172\230\181\174")
  end
  if not Cage.bPointerTarget or not not Cage.bVisualLocked then
    return Match3Failure.Reject("\228\187\133\230\156\128\228\184\138\229\177\130\229\174\158\228\189\147\229\147\141\229\186\148\228\186\164\228\186\146\239\188\140\231\137\162\231\172\188\228\184\141\232\131\189\228\184\142\229\138\168\231\137\169\233\135\141\229\164\141\230\148\190\229\164\167")
  end
  if ByEntity[Board.cells[2].content.id].bVisualLocked then
    return Match3Failure.Reject("\228\184\141\229\143\175\231\167\187\229\138\168\233\155\170\229\157\151\228\184\141\231\173\137\228\186\142\232\162\171\233\148\129")
  end
  local TransparentConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      ObstacleStyles = {
        ["Obstacle.Cage"] = {
          Tint = {
            1,
            1,
            1,
            0
          }
        }
      }
    }
  })
  local TransparentPlan = Match3PresentationPlan.Build(Board, nil, nil, TransparentConfig, "states", 0)
  for _, Node in ipairs(TransparentPlan.nodes) do
    if Node.entityId == Board.cells[1].content.id then
      if not Node.bPointerTarget or not Node.bVisualLocked then
        return Match3Failure.Reject("\233\128\143\230\152\142\232\166\134\231\155\150\229\177\130\228\184\141\229\144\158\228\184\139\229\177\130\229\143\141\233\166\136\239\188\140\228\185\159\228\184\141\232\167\163\233\153\164\231\142\169\230\179\149\233\148\129\229\174\154")
      end
    elseif Node.entityId == Board.cells[1].cover.id and Node.bPointerTarget then
      return Match3Failure.Reject("\229\174\140\229\133\168\233\128\143\230\152\142\232\138\130\231\130\185\228\184\141\232\131\189\228\189\156\228\184\186\230\130\172\230\181\174\231\155\174\230\160\135")
    end
  end
  local Override = Match3ConfigLoader.Load({
    LevelOverrides = {
      VisualStates = {
        Hovered = {EnterSeconds = 0.2}
      },
      GemStyles = {
        ["Gem.Green"] = {
          VisualStates = {Hovered = "Selected"}
        }
      }
    }
  })
  local OverridePlan = Match3PresentationPlan.Build(Board, nil, nil, Override, "states", 0)
  if Override.VisualStates.Hovered.EnterSeconds ~= 0.2 then
    return Match3Failure.Reject("Tests/Match3VisualStateTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "Selected" ~= OverridePlan.nodes[4].visualStates.Hovered then
    return Match3Failure.Reject("\231\139\172\231\171\139\233\162\156\232\137\178\231\187\145\229\174\154\229\191\133\233\161\187\232\162\171\232\138\130\231\130\185\230\182\136\232\180\185")
  end
  if Match3Failure.Try(function()
    Override.VisualStates.Hovered.EnterSeconds = 1
  end) then
    return Match3Failure.Reject("\231\138\182\230\128\129\233\133\141\231\189\174\228\185\159\229\191\133\233\161\187\229\143\170\232\175\187")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      VisualStateBindings = {
        Entity = {Hover = "Hovered"}
      }
    }
  }) then
    return Match3Failure.Reject("\230\156\170\231\159\165\231\138\182\230\128\129\229\191\133\233\161\187\230\138\165\233\148\153")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      VisualStates = {
        Hovered = {ScaleCurveId = "Missing"}
      }
    }
  }) then
    return Match3Failure.Reject("\231\188\186\229\164\177\230\155\178\231\186\191\229\191\133\233\161\187\230\138\165\233\148\153")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      VisualStates = {
        Hovered = {
          ScaleCurveId = "Match3.Effect.ColumnClear"
        }
      }
    }
  }) then
    return Match3Failure.Reject("\230\155\178\231\186\191\231\177\187\229\158\139\228\184\141\229\140\185\233\133\141\229\191\133\233\161\187\230\138\165\233\148\153")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      ObstacleStyles = {
        ["Obstacle.Cage"] = {
          Layers = {
            {
              Label = "\231\172\1881",
              Opacity = 1,
              StateAnimations = {Hovered = "Anim_Hover"}
            }
          }
        }
      }
    }
  }) then
    return Match3Failure.Reject("\229\136\134\229\177\130Sprite\228\184\141\232\131\189\233\157\153\233\187\152\230\142\165\229\143\151UMG\232\135\170\232\186\171\229\138\168\231\148\187")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      SpecialStyles = {
        ["Special.Bomb"] = {
          StateAnimations = {Hovered = "Anim_Hover"}
        }
      }
    }
  }) then
    return Match3Failure.Reject("\231\137\185\230\149\136\229\144\136\230\136\144\229\136\176Sprite\233\162\156\232\137\178\230\151\182\229\191\133\233\161\187\229\156\168\229\135\134\229\164\135\229\137\141\230\139\146\231\187\157\232\135\170\232\186\171UMG\229\138\168\231\148\187")
  end
  local Mobile = Match3ConfigLoader.Load({PlatformId = "Mobile"})
  if Mobile.VisualStateBindings.bEnableMouseHover then
    return Match3Failure.Reject("Tests/Match3VisualStateTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LegacyConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Input = {SelectedScale = 1.3}
    }
  })
  local LegacyPlan = Match3PresentationPlan.Build(Board, nil, nil, LegacyConfig, "states", 0)
  Match3Harness.Eq(LegacyPlan.nodes[1].legacyVisual.SelectedScale, 1.3, "\230\151\167\232\190\147\229\133\165\231\188\169\230\148\190\229\143\170\228\189\156\228\184\186Selected\229\177\130\231\154\132\229\133\188\229\174\185\229\128\188")
  local ExplicitConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Input = {SelectedScale = 1.3},
      GemStyles = {
        ["Gem.Blue"] = {
          VisualStates = {Selected = "Selected"}
        }
      }
    }
  })
  local ExplicitPlan = Match3PresentationPlan.Build(Board, nil, nil, ExplicitConfig, "states", 0)
  if ExplicitPlan.nodes[1].legacyVisual.SelectedScale ~= nil then
    return Match3Failure.Reject("\230\152\190\229\188\143\230\150\176\231\187\145\229\174\154\228\188\152\229\133\136\239\188\140\228\184\141\232\131\189\233\135\141\229\164\141\229\143\160\229\138\160\230\151\167\231\188\169\230\148\190")
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\232\161\168\231\142\176\231\148\159\230\136\144\228\184\141\232\131\189\228\191\174\230\148\185\230\157\131\229\168\129\231\138\182\230\128\129")
  CheckControllerIntentCleanup(Board)
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "Controller\232\167\134\232\167\137\230\132\143\229\155\190\228\184\141\229\190\151\230\143\144\228\186\164\229\145\189\228\187\164\230\136\150\230\148\185\229\143\152\233\154\143\230\156\186")
  local Session = Match3Session.New(Match3LevelRepository.Load("VisualStateDemo"), Catalog)
  local Previous = Session:Snapshot()
  local Result = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  })
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Timeline = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Config, "states", 1)
  for _, Nodes in ipairs({
    Timeline.nodes,
    Timeline.finalNodes
  }) do
    local BottomCount = 0
    local UsedIds = {}
    for _, Node in ipairs(Nodes) do
      if UsedIds[Node.id] then
        return Match3Failure.Reject("\229\186\149\230\157\191\228\184\141\232\131\189\228\184\142\229\174\158\228\189\147\229\138\168\231\148\187\231\137\136\230\156\172\229\164\141\231\148\168\229\144\140\228\184\128\232\138\130\231\130\185\231\188\150\229\143\183")
      end
      UsedIds[Node.id] = true
      if Node.bCellFeedback then
        BottomCount = BottomCount + 1
      end
    end
    Match3Harness.Eq(BottomCount, 24, "\229\144\171\228\184\128\228\184\170\231\169\186\230\180\158\231\154\1325\195\1515\231\155\152\233\157\162\229\156\168\229\145\189\228\187\164\229\144\132\233\152\182\230\174\181\228\191\157\231\149\15324\229\157\151\229\186\149\230\157\191")
  end
end

return Match3Failure.Expose(Match3VisualStateTests)
