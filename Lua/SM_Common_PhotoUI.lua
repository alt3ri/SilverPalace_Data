local json = require("Util/Json/dkjson")
local kSettingInfoEncodeOpts = {
  keyorder = {
    "button_name",
    "status"
  }
}
local kGroupCharacterInfoEncodeOpts = {
  keyorder = {
    "character_id",
    "character_rotation",
    "character_actions",
    "character_face"
  }
}
local kWeatherInfoEncodeOpts = {
  keyorder = {
    "weather_id",
    "adjust_time"
  }
}
local kPhotoTaskInfoEncodeOpts = {
  keyorder = {
    "task_id",
    "is_completed"
  }
}
local SM_Common_PhotoUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PhotoUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PhotoUI/SMC_Common_PhotoUI"):New()
SM_Common_PhotoUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PhotoUI/SL_Common_PhotoUI"):New()

function SM_Common_PhotoUI:OnInitialize(MainModuleConfig)
  self._TrackActionID = 0
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.PhotoUI)
  if self.Handle then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  self.PhotoModule = self:GetOtherSubModule("PhotoModule")
  if not self.PhotoModule then
    _SP.Logger.LogError("SM_Common_PhotoUI:OnInitialize Can not find PhotoModule SubModule")
    return
  end
  if self.PhotoModule then
    self.PhotoModule:StartTakingPhoto()
  end
end

function SM_Common_PhotoUI:OnUnInitialize()
  self:TrackPhotoExit()
  if self.Handle then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.PhotoModule then
    self.PhotoModule:FinishTakingPhoto()
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    RoleManagerModule:ShowCurrentCharacter()
  end
end

function SM_Common_PhotoUI:OnSystemFunctionActive(params)
  self.SwitcherHandle = params.SwitcherHandle
  self:TrackBeginSession(params)
  self:OnOpenUI()
end

function SM_Common_PhotoUI:OnOpenUI()
  self:OpenWidget("UMG_PhotoUI_Main")
end

function SM_Common_PhotoUI:OnSystemFunctionDeActive()
  self:CloseWidget("UMG_PhotoUI_Main")
end

function SM_Common_PhotoUI:TryExitSystem()
  if self.PhotoModule and self.PhotoModule:GetPhotoMode() == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.InSequence then
    if self.SwitcherHandle then
      self.SwitcherHandle:OnSystemExit()
      self.SwitcherHandle = nil
    end
  elseif self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExitToCriticalGroup()
    self.SwitcherHandle = nil
  end
end

function SM_Common_PhotoUI:TrackBeginSession(params)
  self._bTrackExitSent = false
  local SwitcherHandle = params and params.SwitcherHandle
  local ActionID = SwitcherHandle and SwitcherHandle:GetTrackActionID() or 0
  if 0 == ActionID then
    _SP.Logger.LogWarn("SM_Common_PhotoUI:TrackBeginSession SystemFunctionController TrackActionID is 0, fallback UpdateActionID")
    ActionID = _SP.TrackSystem:UpdateActionID("Photo")
  end
  self._TrackActionID = ActionID
  local PhotoModule = self.PhotoModule
  if not PhotoModule or PhotoModule:GetPhotoSource() ~= nil then
    return
  end
  local OpenPhotoSource = PhotoModule.SubModuleConfig.OpenPhotoSource
  local Context = SwitcherHandle and SwitcherHandle.Context
  if not Context then
    _SP.Logger.LogWarn("SM_Common_PhotoUI:TrackBeginSession SwitcherHandle.Context is nil, fallback MainMenu")
    PhotoModule:SetOpenSource(OpenPhotoSource.MainMenu)
    return
  end
  local bFromInputKey = Context:GetSwitchSource() == _SP.SystemFunctionController.Config.SwitchSource.InputKey
  PhotoModule:SetOpenSource(bFromInputKey and OpenPhotoSource.JumpSystem or OpenPhotoSource.MainMenu)
end

function SM_Common_PhotoUI:TrackGetCommonData()
  local PhotoModule = self.PhotoModule
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self._TrackActionID or 0
  event_data.source = tostring(PhotoModule and PhotoModule:GetPhotoSource() or "")
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  event_data.fav_character_id = tostring(RomanticDateModule and RomanticDateModule:GetCharacterID() or "")
  return event_data
end

function SM_Common_PhotoUI:AppendSourceContext(event_data)
  local PhotoModule = self.PhotoModule
  if not PhotoModule then
    return
  end
  local Source = PhotoModule:GetPhotoSource()
  local OpenPhotoSource = PhotoModule.SubModuleConfig.OpenPhotoSource
  if Source == OpenPhotoSource.GamePauseUI then
    local DungeonModule = self:GetOtherSubModule("DungeonModule")
    local DungeonID = DungeonModule and DungeonModule:GetCurrentDungeonID()
    event_data.stage_id = DungeonID and -1 ~= DungeonID and tostring(DungeonID) or ""
    local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
    local BattleFieldID = BattleFieldModule and BattleFieldModule:GetCurrentBattleFieldID()
    event_data.battle_id = BattleFieldID and tostring(BattleFieldID) or ""
  elseif Source == OpenPhotoSource.Interaction then
    local TaskInfo = PhotoModule:GetPhotoTaskTrackInfo()
    event_data.mission_id = TaskInfo and tostring(TaskInfo.TaskID) or ""
    event_data.mission_type = TaskInfo and TaskInfo.TaskType or 0
  end
end

function SM_Common_PhotoUI:TrackPhotoExit()
  if self._bTrackExitSent ~= false then
    return
  end
  self._bTrackExitSent = true
  local event_data = self:TrackGetCommonData()
  self:AppendSourceContext(event_data)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Photo, config.SubCategoryType.Photo_Exit, event_data)
end

function SM_Common_PhotoUI:_GetHideSettingStatus(SettingID)
  local Value = self.PhotoModule and self.PhotoModule:GetPhotoSettingValue(SettingID)
  return 1 == Value and "1" or "2"
end

function SM_Common_PhotoUI:BuildPhotoModelSettingInfo()
  local EPhotoSetting = _SP.DataManager.DataEnumTypeConfig.EPhotoSetting
  local arr = {
    {
      button_name = "1",
      status = self:_GetHideSettingStatus(EPhotoSetting.HideSelf)
    },
    {
      button_name = "2",
      status = self:_GetHideSettingStatus(EPhotoSetting.HideNpc)
    },
    {
      button_name = "3",
      status = self:_GetHideSettingStatus(EPhotoSetting.HideMonster)
    }
  }
  return json.encode(arr, kSettingInfoEncodeOpts)
end

function SM_Common_PhotoUI:BuildPhotoSaveSettingInfo(bPlayerInfoOn, bGameLogoOn)
  local EPhotoSetting = _SP.DataManager.DataEnumTypeConfig.EPhotoSetting
  local arr = {
    {
      button_name = "1",
      status = self:_GetHideSettingStatus(EPhotoSetting.HideSelf)
    },
    {
      button_name = "2",
      status = self:_GetHideSettingStatus(EPhotoSetting.HideNpc)
    },
    {
      button_name = "3",
      status = self:_GetHideSettingStatus(EPhotoSetting.HideMonster)
    },
    {
      button_name = "4",
      status = bPlayerInfoOn and "1" or "2"
    },
    {
      button_name = "5",
      status = bGameLogoOn and "1" or "2"
    }
  }
  return json.encode(arr, kSettingInfoEncodeOpts)
end

function SM_Common_PhotoUI:BuildGroupCharacterInfo()
  local InfoList = self.PhotoModule and self.PhotoModule:GetGroupPhotoCharacterTrackInfo() or {}
  local arr = {}
  for i = 1, #InfoList do
    local Info = InfoList[i]
    arr[i] = {
      character_id = tostring(Info.CharacterID),
      character_rotation = tostring(Info.Rotation),
      character_actions = tostring(Info.AnimationID),
      character_face = tostring(Info.EmojiID)
    }
  end
  if 0 == #arr then
    return "[]"
  end
  return json.encode(arr, kGroupCharacterInfoEncodeOpts)
end

function SM_Common_PhotoUI:BuildWeatherInfo()
  local Info = self.PhotoModule and self.PhotoModule:GetWorldTimeWeatherTrackInfo()
  if not Info then
    return ""
  end
  local arr = {
    {
      weather_id = tostring(Info.WeatherID or ""),
      adjust_time = tostring(Info.TimePeriodID or "")
    }
  }
  return json.encode(arr, kWeatherInfoEncodeOpts)
end

function SM_Common_PhotoUI:BuildPhotoTaskInfo()
  local PhotoModule = self.PhotoModule
  if not PhotoModule or PhotoModule:GetPhotoSource() ~= PhotoModule.SubModuleConfig.OpenPhotoSource.Interaction then
    return nil
  end
  local TaskInfo = PhotoModule:GetPhotoTaskTrackInfo()
  if not TaskInfo then
    return nil
  end
  local arr = {
    {
      task_id = tostring(TaskInfo.TaskID),
      is_completed = "1"
    }
  }
  return json.encode(arr, kPhotoTaskInfoEncodeOpts)
end

return SM_Common_PhotoUI
