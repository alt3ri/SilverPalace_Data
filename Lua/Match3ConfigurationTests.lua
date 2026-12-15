local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3ConfigSchema = require(Match3ModulePath .. "Contracts/Match3ConfigSchema")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ConfigurationTests = {}

local function ExpectError(Callback, Fragment)
  local bSuccess, Reason = Match3Failure.Try(Callback)
  if bSuccess or not tostring(Reason):find(Fragment, 1, true) then
    return Match3Failure.Reject("\233\162\132\230\156\159\233\133\141\231\189\174\233\148\153\232\175\175\229\140\133\229\144\171\239\188\154" .. Fragment .. "\239\188\155\229\174\158\233\153\133\239\188\154" .. tostring(Reason))
  end
end

local function LuaLiteral(Value)
  if type(Value) == "string" then
    return string.format("%q", Value)
  end
  if type(Value) ~= "table" then
    return tostring(Value)
  end
  local Parts = {}
  for Key, Child in pairs(Value) do
    Parts[#Parts + 1] = "[" .. LuaLiteral(Key) .. "]=" .. LuaLiteral(Child)
  end
  return "{" .. table.concat(Parts, ",") .. "}"
end

function Match3ConfigurationTests.Run()
  local First = Match3ConfigLoader.Load()
  if First.GemsByColor[1].StyleId ~= "Gem.Blue" or First.Effects.ColumnClear.DurationSeconds ~= 0.4 then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if First.LoadMode ~= "PackagedModules" or not First.VersionDigest:match("^V5%-") then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  ExpectError(function()
    First.Input.DragFollowRatio = 10
  end, "\229\143\170\232\175\187")
  ExpectError(function()
    First.GemsByColor[1].Tint[1] = 0
  end, "\229\143\170\232\175\187")
  local Mobile = Match3ConfigLoader.Load({PlatformId = "Mobile"})
  if Mobile.Input.SwapTriggerDistanceCells ~= 0.32 or First.Input.SwapTriggerDistanceCells ~= 0.3 then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Level = Match3ConfigLoader.Load({
    PlatformId = "Mobile",
    LevelOverrides = {
      Input = {SwapTriggerDistanceCells = 0.27}
    }
  })
  if Level.Input.SwapTriggerDistanceCells ~= 0.27 then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  ExpectError(function()
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Diagnostics = {
          SpeedSteps = {}
        }
      }
    })
  end, "\229\128\141\233\128\159\230\149\176\231\187\132\228\184\141\232\131\189\228\184\186\231\169\186")
  local Reskin = Match3ConfigLoader.Load({
    LevelOverrides = {
      GemStyles = {
        ["Gem.Blue"] = {
          Tint = {
            1,
            1,
            1,
            1
          }
        }
      },
      Effects = {
        ColumnClear = {DurationSeconds = 0.8}
      }
    }
  })
  if 1 ~= Reskin.GemsByColor[1].Tint[1] or Reskin.Effects.ColumnClear.DurationSeconds ~= 0.8 then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Reskin.GemsByColor[1].ColorId ~= First.GemsByColor[1].ColorId then
    return Match3Failure.Reject("\230\141\162\232\130\164\228\184\141\232\131\189\230\148\185\232\167\132\229\136\153\233\162\156\232\137\178")
  end
  local Merged = Match3ConfigLoader.Merge({
    GoalAnchorNormalized = {0.2, 0.1}
  }, {
    GoalAnchorNormalized = {0.8, 0.9}
  }, Match3ConfigSchema.HUD)
  if 2 ~= #Merged.GoalAnchorNormalized or 0.8 ~= Merged.GoalAnchorNormalized[1] then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  ExpectError(function()
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Input = {DragFllowRatio = 0.8}
      }
    })
  end, "DragFllowRatio")
  ExpectError(function()
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Input = {SwapTriggerDistanceCells = -1}
      }
    })
  end, "\232\140\131\229\155\180")
  ExpectError(function()
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Actions = {SwapCurve = "Typo"}
      }
    })
  end, "\230\158\154\228\184\190\228\184\141\230\148\175\230\140\129")
  ExpectError(function()
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Input = {AxisLockDistanceCells = 0.8}
      }
    })
  end, "\230\150\185\229\144\145\233\148\129\232\183\157\231\166\187")
  local FollowRatio = 0.5
  
  local function SourceReader(SourcePath)
    if SourcePath:sub(1, #Match3ModulePath + 7) ~= Match3ModulePath .. "Config/" then
      return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Data = Match3Util.Copy(require(SourcePath:sub(1, -5)))
    local ConfigurationSource = "local Match3SourceConfiguration = " .. LuaLiteral(Data) .. [[

return Match3SourceConfiguration]]
    return ConfigurationSource
  end
  
  local function PlannerReader(Sheet)
    local Rows = Match3ConfigLoader.ReadPlannerTable(Sheet)
    if "C_Match3GameConfig" == Sheet then
      for _, Row in pairs(Rows) do
        if Row.Key == "Input.DragFollowRatio" and Row.ScopeKind == "Default" then
          Row.NumberValue = FollowRatio
        end
      end
    end
    return Rows
  end
  
  local EditorFirst = Match3ConfigLoader.Load({ReadSource = SourceReader, ReadPlannerTable = PlannerReader})
  FollowRatio = 0.95
  local EditorSecond = Match3ConfigLoader.Load({ReadSource = SourceReader, ReadPlannerTable = PlannerReader})
  if 0.5 ~= EditorFirst.Input.DragFollowRatio or 0.95 ~= EditorSecond.Input.DragFollowRatio then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if EditorFirst.VersionDigest == EditorSecond.VersionDigest or EditorSecond.LoadMode ~= "EditorSourceWhitelist" then
    return Match3Failure.Reject("Tests/Match3ConfigurationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  ExpectError(function()
    Match3ConfigLoader.Load({
      ReadSource = function()
        return "return _SP.MakeClass('bad')"
      end
    })
  end, "_SP")
  ExpectError(function()
    Match3ConfigLoader.Load({
      ReadSource = function(SourcePath)
        if SourcePath:find("Match3ResourceConfig.lua", 1, true) then
          local InvalidResourceSource = "local Match3InvalidResourceConfig = {[\"Match3.Sprite.Technical\"]={Type=\"Texture\",Path=\"bad\"}}" .. [[

return Match3InvalidResourceConfig]]
          return InvalidResourceSource
        end
        return SourceReader(SourcePath)
      end
    })
  end, "\233\157\158\230\179\149\232\181\132\230\186\144\232\183\175\229\190\132")
end

return Match3Failure.Expose(Match3ConfigurationTests)
