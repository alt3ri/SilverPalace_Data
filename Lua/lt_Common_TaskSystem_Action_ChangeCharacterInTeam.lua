local lt_Common_TaskSystem_Action_ChangeCharacterInTeam = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeCharacterInTeam:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeCharacterInTeam:StartLoading_CallFromBase")
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:StartCreating_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeCharacterInTeam:StartCreating_CallFromBase")
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeCharacterInTeam:StartAction_CallFromBase")
  local PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.DelegateHandle_WaitRole = PlayerDetailDataModule:RegisterLAChangeCharacter(self, self.OnCharacterCreated)
    self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeCharacterInTeam:SetMainRoleToCurTeam")
    PlayerDetailDataModule:SetMainRoleToCurTeam()
  else
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:OnCharacterCreated()
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeCharacterInTeam:OnCharacterCreated")
  self:_UnRegisterWaitRole()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:_UnRegisterWaitRole()
  if self.DelegateHandle_WaitRole == nil then
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    PlayerDetailDataModule:UnRegisterLAChangeCharacter(self.DelegateHandle_WaitRole)
  end
  self.DelegateHandle_WaitRole = nil
end

function lt_Common_TaskSystem_Action_ChangeCharacterInTeam:OnUnInitialize_CallFromBase()
  self:_UnRegisterWaitRole()
end

return lt_Common_TaskSystem_Action_ChangeCharacterInTeam
