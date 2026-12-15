local s_BW_MM_POITriggerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_MM_POITriggerSystem:OnConstruct()
  self.POITaskActiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.POIActiveTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "POIActiveTime"))
  self.ActivePOITaskID = 0
  self.LastActivePOITaskID = 0
  self.EnterPOI = false
  self.Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer:Bind(self, self.ShowPOITask)
  self.CurrentActionIDMap = {}
end

function s_BW_MM_POITriggerSystem:OnInitialize()
  local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if LocationPointModule then
    local POITaskRegionSystem = LocationPointModule:GetSubModuleSystem("POITaskRegionSystem")
    if POITaskRegionSystem then
      self.CharacterChangePOITaskHandle = POITaskRegionSystem:BindCharacterPOITaskRegionStateChangeDelegate(self, self.OnActivePOITask)
    end
  end
end

function s_BW_MM_POITriggerSystem:OnUnInitialize()
  self.ActivePOITaskID = 0
  self.Timer:UnBind()
  local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if LocationPointModule then
    local POITaskRegionSystem = LocationPointModule:GetSubModuleSystem("POITaskRegionSystem")
    if POITaskRegionSystem and self.CharacterChangePOITaskHandle then
      POITaskRegionSystem:UnBindCharacterPOITaskRegionStateChangeDelegate(self.CharacterChangePOITaskHandle)
      self.CharacterChangePOITaskHandle = nil
    end
  end
end

function s_BW_MM_POITriggerSystem:GetTaskInfoSystem()
  if self.TaskInfoSystem then
    return self.TaskInfoSystem
  end
  local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if nil ~= TaskSystem and nil ~= TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
    self.TaskInfoSystem = TaskSystem:GetSubModuleSystem("TaskInfoSystem")
  end
end

function s_BW_MM_POITriggerSystem:Debug_TriggerPOITask(POITaskID)
  self:OnActivePOITask(true, POITaskID)
end

function s_BW_MM_POITriggerSystem:Debug_UnTriggerPOITask(POITaskID)
  self:OnActivePOITask(false, POITaskID)
end

function s_BW_MM_POITriggerSystem:OnActivePOITask(BActive, POITaskID, bDestory)
  _SP.Logger.Log("s_BW_MM_POITriggerSystem: OnActivePOITask = " .. tostring(POITaskID) .. " " .. tostring(BActive))
  self:CheckPOIState(POITaskID, BActive)
  self:TrackDataReport_POITaskStateChange(POITaskID, BActive)
  self.EnterPOI = BActive
  self.ActivePOITaskID = POITaskID
  if self.Timer:IsStart() then
    self.Timer:Reset()
  end
  self.Timer:Start(false, self.POIActiveTime)
end

function s_BW_MM_POITriggerSystem:CheckPOIState(POITaskID, BActive)
  if POITaskID == self.ActivePOITaskID and BActive == self.EnterPOI then
    return
  end
end

function s_BW_MM_POITriggerSystem:ShowPOITask()
  if self.POITaskActiveDelegate then
    local ret = {
      POITaskID = self.ActivePOITaskID,
      BActive = self.EnterPOI
    }
    if self.EnterPOI then
      self.ActivePOITaskID = self.ActivePOITaskID
      local C_TaskTaskUITablePOI_Info = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI, self.ActivePOITaskID)
      if not C_TaskTaskUITablePOI_Info then
        _SP.Logger.LogCfgError("C_TaskTaskUITable_POI", self.ActivePOITaskID, nil, "s_BW_MM_POITriggerSystem:ShowPOITask  Get  Table:C_TaskTaskUITable_POI  ID:%d  Failed", self.ActivePOITaskID)
        return
      end
      if C_TaskTaskUITablePOI_Info.showstartUI and C_TaskTaskUITablePOI_Info.showstartUI > 0 then
        local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
        if not MiddlePopupModule then
          _SP.Logger.LogWarn("s_CSM_A_Achievement:UpdateUnlockConditionState MiddleUpPopModule is nil")
          return
        end
        local showData = {
          self.ActivePOITaskID,
          1
        }
        MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.POI, showData)
      end
    else
      self.ActivePOITaskID = 0
    end
    self.POITaskActiveDelegate:Broadcast(ret)
  end
end

function s_BW_MM_POITriggerSystem:BindPOITaskActiveDelegate(luaobject, callback, ...)
  if self.POITaskActiveDelegate ~= nil then
    return self.POITaskActiveDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_MM_POITriggerSystem:UnBindPOITaskActiveDelegate(bind_id)
  if self.POITaskActiveDelegate ~= nil then
    self.POITaskActiveDelegate:UnRegister(bind_id)
  end
end

function s_BW_MM_POITriggerSystem:GetCurActivePOITaskID()
  return self.ActivePOITaskID
end

function s_BW_MM_POITriggerSystem:OnCoreTick(DeltaTime)
  self.Timer:TickEvent(DeltaTime)
end

function s_BW_MM_POITriggerSystem:TrackDataReport_POITaskStateChange(POITaskID, bActive)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  local SubCategory
  if bActive then
    local POITaskActionID = _SP.TrackSystem:UpdateActionID("POITask_StateChange")
    self.CurrentActionIDMap[POITaskID] = POITaskActionID
    event_data.action_id = POITaskActionID
    event_data.mission_id = POITaskID
    SubCategory = config.SubCategoryType.Play_Start
  else
    if self.CurrentActionIDMap[POITaskID] then
      event_data.action_id = self.CurrentActionIDMap[POITaskID]
    else
      event_data.action_id = _SP.TrackSystem:GetActionID("POITask_StateChange") or -1
    end
    event_data.mission_id = POITaskID
    SubCategory = config.SubCategoryType.Play_End
    event_data.result = 1
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.World_Play, SubCategory, event_data)
end

return s_BW_MM_POITriggerSystem
