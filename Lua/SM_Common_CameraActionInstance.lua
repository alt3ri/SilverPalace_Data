local SM_Common_CameraActionInstance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CameraActionInstance.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CameraActionInstance/SMC_Common_CameraActionInstance"):New()
SM_Common_CameraActionInstance.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CameraActionInstance/SL_Common_CameraActionInstance"):New()

function SM_Common_CameraActionInstance:OnConstruct(MainModuleConfig)
  self.CameraActionStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CameraActionEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CameraActionDisableOpenUIKeyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CameraTaskLevelActionLogWarnDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.CameraTaskLevelActionLogMsgDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.TaskCameraActionManagerSystem = self:GetSubModuleSystem("TaskCameraActionInstanceManagerSystem")
  self.FieldOrbCameraSystem = self:GetSubModuleSystem("FieldOrbCamera")
  self.CameraActionTravelSystem = self:GetSubModuleSystem("CameraActionTravel")
end

function SM_Common_CameraActionInstance:OnInitialize(MainModuleConfig)
end

function SM_Common_CameraActionInstance:OnUnInitialize()
  self.CameraActionEndDelegate:RemoveAll()
  self.CameraTaskLevelActionLogWarnDelegate:UnBind()
  self.CameraTaskLevelActionLogMsgDelegate:UnBind()
end

function SM_Common_CameraActionInstance:RegisterCameraActionEndDelegate(LuaObject, Callback, ...)
  return self.CameraActionEndDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_CameraActionInstance:UnRegisterCameraActionEndDelegate(BindID)
  self.CameraActionEndDelegate:UnRegister(BindID)
end

function SM_Common_CameraActionInstance:RegisterCameraActionStartDelegate(LuaObject, Callback, ...)
  return self.CameraActionStartDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_CameraActionInstance:UnRegisterCameraActionStartDelegate(BindID)
  self.CameraActionStartDelegate:UnRegister(BindID)
end

function SM_Common_CameraActionInstance:RegisterCameraActionDisableOpenUIKeyDelegate(LuaObject, Callback, ...)
  return self.CameraActionDisableOpenUIKeyDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_CameraActionInstance:UnRegisterCameraActionDisableOpenUIKeyDelegate(BindID)
  self.CameraActionDisableOpenUIKeyDelegate:UnRegister(BindID)
end

function SM_Common_CameraActionInstance:BindCameraTaskLevelActionLogWarnDelegate(LuaObject, Callback, ...)
  return self.CameraTaskLevelActionLogWarnDelegate:Bind(LuaObject, Callback, ...)
end

function SM_Common_CameraActionInstance:UnBindCameraTaskLevelActionLogWarnDelegate()
  self.CameraTaskLevelActionLogWarnDelegate:UnBind()
end

function SM_Common_CameraActionInstance:BindCameraTaskLevelActionLogMsgDelegate(LuaObject, Callback, ...)
  return self.CameraTaskLevelActionLogMsgDelegate:Bind(LuaObject, Callback, ...)
end

function SM_Common_CameraActionInstance:UnBindCameraTaskLevelActionLogMsgDelegate()
  self.CameraTaskLevelActionLogMsgDelegate:UnBind()
end

function SM_Common_CameraActionInstance:OnCameraActionEnd()
  self.CameraActionEndDelegate:Broadcast()
end

function SM_Common_CameraActionInstance:OnCameraActionStart(CameraActionConfigID)
  self.CameraActionStartDelegate:Broadcast(CameraActionConfigID)
end

function SM_Common_CameraActionInstance:OnCameraActionDisableOpenUIKey(bDisable)
  self.CameraActionDisableOpenUIKeyDelegate:Broadcast(bDisable)
end

function SM_Common_CameraActionInstance:ExecuteCameraTaskLevelActionLogMsgDelegate(Log)
  self.CameraTaskLevelActionLogMsgDelegate:Execute(Log)
end

function SM_Common_CameraActionInstance:ExecuteCameraTaskLevelActionLogWarnDelegate(Log)
  self.CameraTaskLevelActionLogWarnDelegate:Execute(Log)
end

function SM_Common_CameraActionInstance:StartCameraActionInstance(TableConfigID)
  self.TaskCameraActionManagerSystem:StartCameraActionInstance(TableConfigID)
end

function SM_Common_CameraActionInstance:StopCameraActionInstance()
  self.TaskCameraActionManagerSystem:StopCameraActionInstance()
end

function SM_Common_CameraActionInstance:StartWaitCameraActionToTravel(ConfigID, MapID, WaitSec)
  self.CameraActionTravelSystem:StartWaitCameraActionToTravel(ConfigID, MapID, WaitSec)
end

function SM_Common_CameraActionInstance:RequestActivateFieldOrb(FieldOrbID)
  if type(FieldOrbID) ~= "string" or "" == FieldOrbID then
    _SP.Logger.LogError("SM_Common_CameraActionInstance:RequestActivateFieldOrb invalid FieldOrbID: %s", tostring(FieldOrbID))
    return false
  end
  self.FieldOrbCameraSystem:RequestActivateFieldOrb(FieldOrbID)
  return true
end

function SM_Common_CameraActionInstance:DeactivateFieldOrbByID(FieldOrbID)
  if type(FieldOrbID) ~= "string" or "" == FieldOrbID then
    _SP.Logger.LogError("SM_Common_CameraActionInstance:DeactivateFieldOrbByID invalid FieldOrbID: %s", tostring(FieldOrbID))
    return false
  end
  self.FieldOrbCameraSystem:DeactivateFieldOrbByID(FieldOrbID)
  return true
end

function SM_Common_CameraActionInstance:GMTest_ToggleDisableUIBlackFade()
end

function SM_Common_CameraActionInstance:NeedAutoTickSystem()
  return true
end

return SM_Common_CameraActionInstance
