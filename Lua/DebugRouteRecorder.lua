local JsonPretty = require("Global/GlobalSystem/AutomationSystem/Tool/UIAutoTestRecorder/UIAutoTestJsonPretty")
local M = {
  Recording = false,
  Pending = false,
  Serial = 0
}
local LOG_PATH = "Logs/SilverPalace.log"

local function SavedPath(relative)
  return _SP.PathUtil.CombinePathByType(relative, _SP.PathUtil.DirectoryType.Saved)
end

function M:Status(message)
  _SP.Logger.Log("[DebugRouteRecorder] " .. message)
end

function M.ParsePoints(text)
  local points = {}
  for line in string.gmatch(text or "", "[^\r\n]+") do
    if line:find("Node:Keep_PrintPlayerPosition", 1, true) and line:find("Type:PlayerPosition", 1, true) then
      local x, y, z = line:match("%[Position:([%d%.%-eE+]+),([%d%.%-eE+]+),([%d%.%-eE+]+)%]")
      x, y, z = tonumber(x), tonumber(y), tonumber(z)
      if x and y and z then
        points[#points + 1] = {
          Index = #points + 1,
          Target = string.format("%.3f,%.3f,%.3f", x, y, z)
        }
      end
    end
  end
  return points
end

function M.BuildCase(points)
  local children = {
    {
      NodeType = "ModeCombination",
      ReferencedMode = "EnterSplashAutoLoginCombined",
      BindList = {
        {
          Key = "EnterWaitTime",
          ParameterName = "EnterWaitTime"
        },
        {Key = "AccountId", ParameterName = "AccountId"},
        {Key = "Password", ParameterName = "Password"},
        {Key = "ServerName", ParameterName = "ServerName"},
        {
          Key = "GMCommandList",
          ParameterName = "GMCommandList"
        },
        {
          Key = "SettingList",
          Value = {
            "2,1000501,1",
            "2,1000502,1"
          }
        }
      }
    },
    {
      StrategyName = "CloseAllGuide",
      NodeType = "Leaf",
      EnterCondition = "",
      ExitCondition = "",
      WaitTime = 0,
      Timeout = 60
    }
  }
  local targets = {}
  for _, point in ipairs(points) do
    targets[#targets + 1] = point.Target
  end
  children[#children + 1] = {
    NodeType = "Foreach",
    Timeout = math.max(1300, #points * 1300),
    ForeachList = {Value = targets},
    CurrentContextName = "ResultTaskPoint",
    IndexContextName = "RecordedPointIndex",
    Child = {
      NodeType = "Sequence",
      Timeout = 1300,
      ChildList = {
        {
          StrategyName = "PathFindingExecute",
          NodeType = "Leaf",
          EnterCondition = "",
          SkipCondition = "",
          WaitTime = 0,
          Timeout = 600,
          AttributeList = {
            {
              Key = "Target",
              ContextName = "ResultTaskPoint"
            },
            {
              Key = "Result",
              ContextName = "CurrentNavigateResult"
            },
            {
              Key = "EndPosErrorOpt",
              Value = 0
            }
          }
        },
        {
          StrategyName = "Task_TeleportPoint",
          NodeType = "Leaf",
          EnterCondition = "CurrentNavigateResult == 0",
          ExitCondition = "",
          SkipCondition = "CurrentNavigateResult == 1",
          Timeout = 600,
          AttributeList = {
            {
              Key = "Target",
              ContextName = "ResultTaskPoint"
            },
            {
              Key = "Rotation",
              ContextName = "ResultNavRotation",
              Default = "nil"
            },
            {
              Key = "Result",
              ContextName = "CurrentNavigateResult"
            }
          }
        }
      }
    }
  }
  return {
    ParameterList = {
      Mode = "RecordedRoute",
      GMCommandList = {
        "condition_unlock_all",
        "init_gender 2",
        "task_finish 10001 1",
        "task_finish 11001 1",
        "jump_map 100001001001",
        "GMCancelUsingTmpTeam",
        "level_team 30 0"
      }
    },
    Import = {
      "Base/EnterSplashAutoLoginCombined"
    },
    desc = "Recorded route with Task_11002 login/setup; move, teleport on navigation failure",
    TreeList = {
      {
        Mode = "RecordedRoute",
        RootNode = {
          NodeType = "Sequence",
          Timeout = 2460 + #points * 1300,
          ChildList = children
        }
      }
    }
  }
end

function M:RemoveTick()
  if self.TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function M:Start(interval, recordThreshold)
  interval = (nil == interval or "" == interval) and 3 or tonumber(interval)
  recordThreshold = (nil == recordThreshold or "" == recordThreshold) and 30 or tonumber(recordThreshold)
  if not interval or interval ~= interval or interval <= 0 or interval == math.huge or 0 ~= interval % 1 then
    return false, "\230\151\182\233\151\180\233\151\180\233\154\148\229\191\133\233\161\187\230\152\175\230\173\163\230\149\180\230\149\176\239\188\136\231\167\146\239\188\137"
  end
  if not recordThreshold or recordThreshold ~= recordThreshold or recordThreshold < 0 or recordThreshold == math.huge or 0 ~= recordThreshold % 1 then
    return false, "\229\189\149\229\136\182\232\175\175\229\183\174\229\191\133\233\161\187\230\152\175\229\164\167\228\186\142\231\173\137\228\186\1420\231\154\132\230\149\180\230\149\176"
  end
  if self.Recording then
    return false, "\230\173\163\229\156\168\229\189\149\229\136\182\239\188\140\232\175\183\231\130\185\229\135\187\226\128\156\229\129\156\230\173\162\229\189\149\229\136\182\229\185\182\229\175\188\229\135\186\226\128\157GM \231\187\147\230\157\159"
  end
  if self.Pending then
    return false, "\230\173\163\229\156\168\231\173\137\229\190\133\230\151\165\229\191\151\229\134\153\229\133\165\229\185\182\229\175\188\229\135\186\239\188\140\232\175\183\231\168\141\229\128\153"
  end
  local conductor = _SP.AutomationSystem and _SP.AutomationSystem.ConductorInstance
  if not conductor or type(conductor.RunCommand) ~= "function" then
    return false, "Automation \228\184\141\229\143\175\231\148\168"
  end
  if nil ~= conductor.Args then
    return false, "\229\183\178\230\156\137\232\135\170\229\138\168\229\140\150\232\191\144\232\161\140\239\188\140\232\175\183\229\133\136\229\129\156\230\173\162\239\188\140\233\129\191\229\133\141\229\185\178\230\137\176\229\133\182\228\187\150\231\148\168\228\190\139"
  end
  self.Serial = self.Serial + 1
  self.Session = os.date("%Y%m%d_%H%M%S") .. "_" .. self.Serial
  local config = {
    ParameterList = {
      Mode = "RecordPlayerRoute"
    },
    TreeList = {
      {
        Mode = "RecordPlayerRoute",
        RootNode = {
          NodeType = "Sequence",
          Timeout = 604801,
          KeepList = {
            {
              StrategyName = "Keep_PrintPlayerPosition",
              AttributeList = {
                {
                  Key = "PrintInterval",
                  Value = interval
                },
                {
                  Key = "PositionThreshold",
                  Value = recordThreshold
                }
              }
            }
          },
          ChildList = {
            {
              NodeType = "Leaf",
              StrategyName = "Custom_WaitTime",
              Timeout = 604801,
              AttributeList = {
                {Key = "WaitTime", Value = "604800"}
              }
            }
          }
        }
      }
    }
  }
  local relative = "AutomationConfig/RecordedRoute/_RecordPlayerRoute.json"
  local saved = _SP.LoadManager:SaveStringToFile(relative, JsonPretty.Encode(config), _SP.PathUtil.DirectoryType.Saved, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
  if true ~= saved then
    return false, "\230\151\160\230\179\149\228\191\157\229\173\152\229\189\149\229\136\182\233\133\141\231\189\174"
  end
  local file = io.open(SavedPath(LOG_PATH), "rb")
  self.Offset = file and file:seek("end") or 0
  if file then
    file:close()
  end
  _SP.Logger.Log("RouteRecorder|" .. self.Session .. "|Begin")
  if true ~= conductor:RunCommand("UseConfigMode=0 AutoName=RecordedRoute/_RecordPlayerRoute") then
    return false, "Automation \230\139\146\231\187\157\229\144\175\229\138\168\229\189\149\229\136\182"
  end
  self.Conductor, self.RunArgs = conductor, conductor.Args
  self.Interval, self.RecordThreshold = interval, recordThreshold
  self.Recording = true
  local message = string.format("\229\189\149\229\136\182\229\183\178\229\188\128\229\167\139\239\188\140\230\175\143%d\231\167\146\233\135\135\231\130\185\239\188\140\229\189\149\229\136\182\232\175\175\229\183\174%d\239\188\155\229\133\179\233\151\173\233\157\162\230\157\191\231\187\167\231\187\173\229\189\149\229\136\182\239\188\140\231\130\185\229\135\187\229\129\156\230\173\162\229\189\149\229\136\182 GM \229\144\142\229\175\188\229\135\186", interval, recordThreshold)
  self:Status(message)
  return true, message
end

function M:TryExport()
  local file = io.open(SavedPath(LOG_PATH), "rb")
  if not file then
    return false, "\230\151\160\230\179\149\232\175\187\229\143\150 " .. LOG_PATH
  end
  local size = file:seek("end") or 0
  local offset = size >= self.Offset and self.Offset or 0
  file:seek("set", offset)
  local text = file:read("*a") or ""
  local beginMarker = "RouteRecorder|" .. self.Session .. "|Begin"
  local endMarker = "RouteRecorder|" .. self.Session .. "|End"
  text = text:gsub("%z", "")
  local first = text:find(beginMarker, 1, true)
  local last = text:find(endMarker, 1, true)
  if (not first or not last) and offset > 0 then
    file:seek("set", 0)
    text = (file:read("*a") or ""):gsub("%z", "")
    first = text:find(beginMarker, 1, true)
    last = text:find(endMarker, 1, true)
  end
  file:close()
  if not first or not last then
    return false, string.format("\230\156\170\230\137\190\229\136\176\230\156\172\230\172\161\232\181\183\230\173\162\230\160\135\232\174\176\239\188\154path=%s size=%d offset=%d Begin=%s End=%s", SavedPath(LOG_PATH), size, self.Offset, tostring(nil ~= first), tostring(nil ~= last))
  end
  local points = self.ParsePoints(text:sub(first + #beginMarker, last - 1))
  if 0 == #points then
    return false, "\230\178\161\230\156\137\230\156\137\230\149\136\229\157\144\230\160\135\239\188\155\232\135\179\229\176\145\229\189\149\229\136\182\228\184\128\228\184\170\233\135\135\230\160\183\233\151\180\233\154\148\229\185\182\231\167\187\229\138\168\229\144\142\229\134\141\229\129\156\230\173\162"
  end
  local relative = "AutomationConfig/RecordedRoute/Route_" .. self.Session .. ".json"
  local ok, result = pcall(function()
    return _SP.LoadManager:SaveStringToFile(relative, JsonPretty.Encode(self.BuildCase(points)), _SP.PathUtil.DirectoryType.Saved, _SP.LoadManager.EncodingOptions.ForceUTF8WithoutBOM)
  end)
  if not ok or true ~= result then
    return false, "\228\191\157\229\173\152\229\164\177\232\180\165\239\188\154" .. relative
  end
  self:Status(string.format("\229\183\178\229\175\188\229\135\186 %d \228\184\170\231\130\185\239\188\154Saved/%s", #points, relative))
  self.LastOutput = relative
  return true
end

function M:OnTick(delta)
  self.Elapsed = self.Elapsed + delta
  if self.Pending and self.Elapsed >= 0.5 then
    self.Elapsed = 0
    self.ExportAttempts = self.ExportAttempts + 1
    local ok, err = self:TryExport()
    if ok or self.ExportAttempts >= 10 then
      self.Pending = false
      self:RemoveTick()
      if not ok then
        self:Status("\229\175\188\229\135\186\229\164\177\232\180\165\239\188\154" .. tostring(err) .. "\239\188\155\229\142\159\229\167\139\230\151\165\229\191\151\228\191\157\231\149\153\229\156\168 " .. LOG_PATH)
      end
    end
  end
end

function M:StopAndExport(reason)
  if not self.Recording then
    return
  end
  self:Status("\229\129\156\230\173\162\229\189\149\229\136\182\239\188\140\229\142\159\229\155\160\239\188\154" .. tostring(reason or "\229\129\156\230\173\162\229\189\149\229\136\182 GM"))
  self.Recording = false
  self:RemoveTick()
  if self.Conductor and self.Conductor.Args == self.RunArgs then
    self.Conductor:StopCommand()
  end
  _SP.Logger.Log("RouteRecorder|" .. self.Session .. "|End")
  self.Conductor, self.RunArgs = nil, nil
  self.Pending, self.Elapsed, self.ExportAttempts = true, 0, 0
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTick)
end

return M
