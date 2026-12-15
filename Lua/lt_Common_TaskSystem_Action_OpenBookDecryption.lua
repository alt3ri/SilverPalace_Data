local lt_Common_TaskSystem_Action_OpenBookDecryption = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OpenBookDecryption:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenBookDecryption:OnConstruct_CallFromBase Error client_param1 is nil")
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenBookDecryption:OnConstruct_CallFromBase client_param1 : %s", tostring(ActionConfig.client_param1))
  self.TargetDecryptionID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OpenBookDecryption:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenBookDecryption:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenBookDecryption:StartAction_CallFromBase(...)
  self.ParentSystem.TickManager:RegisterTickObject(self)
  _SP.ModuleManager:StartSwitchSubModuleGroup({
    "BookDecryption"
  }, {"CommonUI"}, self.TargetDecryptionID)
end

function lt_Common_TaskSystem_Action_OpenBookDecryption:OnCoreTick()
  local BookDecryptionSubModule = self.ParentSubModule:GetOtherSubModule("BookDecryption")
  if nil ~= BookDecryptionSubModule then
    self.BookSystem = BookDecryptionSubModule:GetSubModuleSystem("BookDecryption")
    if nil ~= self.BookSystem and nil == self.DelegateHandle_BookDecryption then
      self.DelegateHandle_BookDecryption = self.BookSystem.OnBookDecryptionFinishDelegate:Register(self, self.OnBookDecryptionFinished)
    end
  end
end

function lt_Common_TaskSystem_Action_OpenBookDecryption:OnBookDecryptionFinished(FieldID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenBookDecryption:OnBookDecryptionFinished FieldID : %s , Need FieldID : %s", tostring(FieldID), tostring(self.TargetDecryptionID))
  if FieldID == self.TargetDecryptionID then
    self:OnActionEnd_Base()
    if self.BookSystem ~= nil then
      self.BookSystem.OnBookDecryptionFinishDelegate:UnRegister(self.DelegateHandle_BookDecryption)
      self.DelegateHandle_BookDecryption = nil
    end
  end
end

function lt_Common_TaskSystem_Action_OpenBookDecryption:OnUnInitialize_CallFromBase()
  self.ParentSystem.TickManager:UnRegisterTickObject(self)
  if self.DelegateHandle_BookDecryption ~= nil and nil ~= self.BookSystem then
    self.BookSystem.OnBookDecryptionFinishDelegate:UnRegister(self.DelegateHandle_BookDecryption)
    self.DelegateHandle_BookDecryption = nil
  end
end

return lt_Common_TaskSystem_Action_OpenBookDecryption
