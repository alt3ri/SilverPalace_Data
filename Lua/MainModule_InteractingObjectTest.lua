local MainModule_InteractingObjectTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_InteractingObjectTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_InteractingObjectTest/MainModuleConfig_InteractingObjectTest"):New()
MainModule_InteractingObjectTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_InteractingObjectTest/SubModuleList_InteractingObjectTest"):New()

function MainModule_InteractingObjectTest:OnConstruct()
  self.Timer = 5
  self.IntTest = 0
end

function MainModule_InteractingObjectTest:OnInitialize()
end

function MainModule_InteractingObjectTest:OnCoreTick(DeltaTime)
end

function MainModule_InteractingObjectTest:NeedAutoTickMainModule()
  return true
end

function MainModule_InteractingObjectTest:OnLoadingOver(...)
  _SP.Logger.LogWithGFrameNumber("MainModule_InteractingObjectTest OnLoadingOver")
  self.ObjectHandle = self.LoadingHandle:CreateLoadedInteractingObject(_SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(100, 100, 100), _SP.BaseType.FRotator:new(0, 0, 0)), 0)
  self.ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnCreateOver)
  self.ObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingStateChange)
end

function MainModule_InteractingObjectTest:OnCreateOver(...)
  _SP.Logger.LogWithGFrameNumber("MainModule_InteractingObjectTest OnCreateOver")
  self:GetSubModule("InteractingObjectSubModule"):ShowAllInteractingDebug(true)
end

function MainModule_InteractingObjectTest:OnInteractingStateChange(InstanceID, LastState, CurrentState)
  _SP.Logger.LogWithGFrameNumber("MainModule_InteractingObjectTest:OnInteractingStateChange InstanceID : %s , LastState : %s , CurrentState : %s ", tostring(InstanceID), tostring(LastState), tostring(CurrentState))
end

function MainModule_InteractingObjectTest:OnUnInitialize()
end

function MainModule_InteractingObjectTest:IsMainModuleInitializeBySelf()
  return false
end

function MainModule_InteractingObjectTest:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_InteractingObjectTest
