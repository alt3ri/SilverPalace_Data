local s_HR_HR_HorseRaceTrackSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local json = require("Util/Json/dkjson")

function s_HR_HR_HorseRaceTrackSystem:OnConstruct()
end

function s_HR_HR_HorseRaceTrackSystem:InitData()
  local HRSubModule = self.GetSubModule(self)
  self.HRGameplayStateChangeHandle = HRSubModule:RegisterHorseRaceGameplayStateChange(self, self.OnHRGameplayStateChange)
  self.HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  self.HorseRaceProcessSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceProcessSystem")
  self.action_id = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not self.action_id then
    _SP.Logger.LogError("HorseRaceTrac Cant Get ServerTime")
  else
    self.action_id = math.floor(self.action_id)
  end
  self.play_id = 0
  self.track_id = self.HorseRaceGameplaySystem.RaceTrackID
  self.track_type = self.HorseRaceGameplaySystem.bIsTaskTrack == true and 2 or 1
  self.character_id = self.HorseRaceGameplaySystem.CharacterID
  self.mount_id = self.HorseRaceGameplaySystem.HorseID
  self.npc_id = ""
  for i, v in ipairs(self.HorseRaceGameplaySystem.NPCInfoList) do
    if 1 == i then
      self.npc_id = v.NPCID
    else
      self.npc_id = self.npc_id .. "_" .. v.NPCID
    end
  end
  self.interact_info = {}
end

function s_HR_HR_HorseRaceTrackSystem:OnHRGameplayStateChange(OldState, NewState)
  if NewState == UE.ESPHorseRaceState.Start then
    self.play_id = self.play_id + 1
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.track_id = self.track_id
    event_data.track_type = self.track_type
    event_data.character_id = self.character_id
    event_data.mount_id = self.mount_id
    event_data.mode = 1
    event_data.npc_id = self.npc_id
    event_data.is_retry = 1 == self.HorseRaceGameplaySystem.CurRaceTime and 0 or 1
    event_data.play_id = self.play_id
    event_data.action_id = self.action_id
    _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Horse_Challenge, _SP.TrackSystem.Config.SubCategoryType.Horse_Challenge_Start, event_data)
  elseif NewState == UE.ESPHorseRaceState.Finish then
    self:SendEndRace(3)
  end
end

function s_HR_HR_HorseRaceTrackSystem:SendEndRace(reason)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.reason = reason
  event_data.track_id = self.track_id
  local PorcessDatas = self.HorseRaceProcessSystem:GetRaceProgressData()
  local rank = 1
  if PorcessDatas then
    if 3 == reason then
      for _, entry in pairs(PorcessDatas) do
        if entry.IsPlayer == false and entry.IsFinished == true then
          rank = rank + 1
        end
      end
    elseif 1 == reason or 2 == reason then
      local playerProcess
      for _, entry in pairs(PorcessDatas) do
        if entry.IsPlayer == true then
          playerProcess = entry.Process
          break
        end
      end
      if playerProcess then
        for _, entry in pairs(PorcessDatas) do
          if entry.IsPlayer == false and playerProcess < entry.Process then
            rank = rank + 1
          end
        end
      end
    end
  end
  event_data.rank = rank
  event_data.character_id = self.character_id
  event_data.mount_id = self.mount_id
  event_data.mode = 1
  event_data.npc_ids = self.npc_id
  event_data.is_retry = 1 == self.HorseRaceGameplaySystem.CurRaceTime and 0 or 1
  event_data.duration = self.HorseRaceProcessSystem.CurProcessTime
  event_data.progress = self.HorseRaceProcessSystem.CurPlayerRacePathProcess
  event_data.play_id = self.play_id
  event_data.action_id = self.action_id
  event_data.interact_info = json.encode(self.interact_info)
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Horse_Challenge, _SP.TrackSystem.Config.SubCategoryType.Horse_Challenge_End, event_data)
  self.interact_info = {}
end

function s_HR_HR_HorseRaceTrackSystem:SendInterrupt()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.play_id = self.play_id
  event_data.duration = self.HorseRaceProcessSystem.CurProcessTime
  event_data.progress = self.HorseRaceProcessSystem.CurPlayerRacePathProcess
  event_data.track_id = self.track_id
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Horse_Challenge, _SP.TrackSystem.Config.SubCategoryType.Horse_Challenge_Interrupt, event_data)
end

function s_HR_HR_HorseRaceTrackSystem:SendMenuClick(reason)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.button_name = reason
  event_data.track_id = self.track_id
  event_data.duration = self.HorseRaceProcessSystem.CurProcessTime
  event_data.progress = self.HorseRaceProcessSystem.CurPlayerRacePathProcess
  event_data.play_id = self.play_id
  event_data.action_id = self.action_id
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Horse_Challenge, _SP.TrackSystem.Config.SubCategoryType.Horse_Challenge_Menu, event_data)
end

function s_HR_HR_HorseRaceTrackSystem:SendInteractive(item_id, item_type, result)
  if 1 == result then
    local type_key = tostring(item_type)
    if self.interact_info[type_key] then
      self.interact_info[type_key] = self.interact_info[type_key] + 1
    else
      self.interact_info[type_key] = 1
    end
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.play_id = self.play_id
  event_data.track_id = self.track_id
  event_data.item_id = item_id
  event_data.item_type = item_type
  event_data.interact_result = result
  event_data.action_id = self.action_id
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Horse_Challenge, _SP.TrackSystem.Config.SubCategoryType.Horse_Challenge_Track_Interactive, event_data)
end

function s_HR_HR_HorseRaceTrackSystem:TrackDataReport_HorseRace_MountSelect(Params)
  Params = Params or {}
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(self.SubModuleConfig.TrackDataReportActionName.MountSelect)
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.mount_uid = tostring(Params.mount_uid or "")
  event_data.skin_id = tostring(Params.skin_id or "")
  event_data.skin_id_before = tostring(Params.skin_id_before or "")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Mount, _SP.TrackSystem.Config.SubCategoryType.Mount_Race_Select, event_data)
end

function s_HR_HR_HorseRaceTrackSystem:OnUnInitialize()
  if self.HRGameplayStateChangeHandle then
    local HRSubModule = self.GetSubModule(self)
    HRSubModule:UnRegisterHorseRaceGameplayStateChange(self.HRGameplayStateChangeHandle)
    self.HRGameplayStateChangeHandle = nil
  end
  self.HorseRaceGameplaySystem = nil
  self.HorseRaceProcessSystem = nil
  self.interact_info = nil
end

return s_HR_HR_HorseRaceTrackSystem
