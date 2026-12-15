local It_Common_Menu_TrackHelper = {}
local json = require("Util/Json/dkjson")

function It_Common_Menu_TrackHelper:OnConstruct()
end

function It_Common_Menu_TrackHelper:ReportExposure(buttonConfigs)
  local reportList = {}
  local RedDotUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("RedDotUI")
  for _, btnInfos in pairs(buttonConfigs) do
    for _, info in ipairs(btnInfos) do
      if info.JumpID and _SP.SystemFunctionController:IsSystemJumpUnlock(info.JumpID) then
        local Red_dot = "0"
        if RedDotUIModule and info.RedDotID then
          Red_dot = RedDotUIModule:IsRedDotActive(info.RedDotID) and "1" or "0"
        end
        reportList[#reportList + 1] = {
          system_name = info.JumpID,
          red_dot = Red_dot
        }
      end
    end
  end
  if #reportList > 0 then
    local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Home_Unlock")
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    local System_Info = json.encode(reportList, {indent = true})
    event_data.system_info = System_Info
    local config = _SP.TrackSystem.Config
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Home, config.SubCategoryType.Home_Exposure, event_data)
  end
end

function It_Common_Menu_TrackHelper:ReportButtonClick(jumpID, redDotID)
  if not jumpID then
    return
  end
  local Red_dot = "0"
  local RedDotUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("RedDotUI")
  if RedDotUIModule and redDotID then
    Red_dot = RedDotUIModule:IsRedDotActive(redDotID) and "1" or "0"
  end
  local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Home_Unlock")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_name = tostring(jumpID)
  event_data.red_dot = Red_dot
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Home, config.SubCategoryType.Home, event_data)
end

function It_Common_Menu_TrackHelper:ReportHomeButtonClick(jumpID, redDotID)
  if not jumpID then
    return
  end
  local Red_dot = "0"
  local RedDotUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("RedDotUI")
  if RedDotUIModule and redDotID then
    Red_dot = RedDotUIModule:IsRedDotActive(redDotID) and "1" or "0"
  end
  local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Home_Unlock")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_name = tostring(jumpID)
  event_data.red_dot = Red_dot
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Main, config.SubCategoryType.Main, event_data)
end

function It_Common_Menu_TrackHelper:ReportGetAwayFromStuckClick()
  local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Home_Unlock")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Home, config.SubCategoryType.UnStuck, event_data)
end

function It_Common_Menu_TrackHelper:ReportRouletteClick(jumpID, redDotID)
  if not jumpID then
    return
  end
  local Red_dot = "0"
  local RedDotUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("RedDotUI")
  if RedDotUIModule and redDotID then
    Red_dot = RedDotUIModule:IsRedDotActive(redDotID) and "1" or "0"
  end
  local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Home_Unlock")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_name = tostring(jumpID)
  event_data.red_dot = Red_dot
  event_data.source = tostring(_SP.ModuleManager.CurrentModuleType)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Roulette, config.SubCategoryType.Roulette, event_data)
end

return It_Common_Menu_TrackHelper
