local lt_Common_TaskSystem_Action_PrepareHorseData = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PrepareHorseData:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("LA - PrepareHorseData:OnConstruct ActionConfig is nil")
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("LA - PrepareHorseData:OnConstruct ActionConfig client_param1 is nil")
    return
  end
  if nil == ActionConfig.client_param2 or "" == ActionConfig.client_param2 then
    self:LevelActionLogWarn("LA - PrepareHorseData:OnConstruct ActionConfig client_param2 is nil")
    return
  end
  self.TrackID = tonumber(ActionConfig.client_param1)
  self.CharacterID = tonumber(ActionConfig.client_param2)
  local pdd = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if nil ~= pdd and (self.CharacterID == pdd:GetMainCharacterID_Male() or self.CharacterID == pdd:GetMainCharacterID_Female()) then
    self.CharacterID = pdd:GetCurrentMainCharacterID()
  end
  self:LevelActionLog("LA - PrepareHorseData:OnConstruct TrackID : %d , CharID : %d", self.TrackID, self.CharacterID)
end

function lt_Common_TaskSystem_Action_PrepareHorseData:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_PrepareHorseData:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PrepareHorseData:StartAction_CallFromBase()
  self:LevelActionLog("LA - PrepareHorseData:StartAction")
  self.GameSystemDisp = self.ParentSystem:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameSystemDisp ~= nil then
    self.DispatchFinishBindID = self.GameSystemDisp:RegisterSystemDeActiveFinishDelegate(self, self.OnSystemDispatchFinish)
    self.GameSystemDisp:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_HR_HorseRaceData, {
      TrackID = self.TrackID,
      CharacterID = self.CharacterID
    })
    self:LevelActionLog("LA - PrepareHorseData:PushRequest")
  else
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_PrepareHorseData:OnSystemDispatchFinish(last_system_function_type, execute_params, deactive_finish_params)
  self:LevelActionLog("LA - PrepareHorseData:OnSystemDispatchFinish Enter")
  if last_system_function_type == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_HR_HorseRaceData then
    self:LevelActionLog("LA - PrepareHorseData:OnSystemDispatchFinish s_CSM_HR_HorseRaceData finished")
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_PrepareHorseData:OnActionEnd_CallFromBase()
  if self.DispatchFinishBindID ~= nil and nil ~= self.GameSystemDisp then
    self.GameSystemDisp:UnRegisterSystemDeActiveFinishDelegate(self.DispatchFinishBindID)
    self.DispatchFinishBindID = nil
  end
end

function lt_Common_TaskSystem_Action_PrepareHorseData:OnUnInitialize_CallFromBase()
  if self.DispatchFinishBindID ~= nil and nil ~= self.GameSystemDisp then
    self.GameSystemDisp:UnRegisterSystemDeActiveFinishDelegate(self.DispatchFinishBindID)
    self.DispatchFinishBindID = nil
  end
end

return lt_Common_TaskSystem_Action_PrepareHorseData
