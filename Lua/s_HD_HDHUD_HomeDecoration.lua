local s_HD_HDHUD_HomeDecoration = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HD_HDHUD_HomeDecoration:OnInitialize()
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.HUD_RealtyFuncEntry)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function s_HD_HDHUD_HomeDecoration:OnUnInitialize()
  self:ReleaseOperationController()
  self:ReleaseMobileOperationController()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle = nil
  end
end

function s_HD_HDHUD_HomeDecoration:OnActive()
  self:UpdateOperationController()
  self:InitMobileOperationController()
end

function s_HD_HDHUD_HomeDecoration:UpdateOperationController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.OperationTipController = CommonUISubModule:GetOperationTipController("RealtyFuncEntry")
  end
  if self.OperationTipController then
    self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.HomeDecoration)
    self.OperationTipController:Activate()
  end
end

function s_HD_HDHUD_HomeDecoration:ReleaseOperationController()
  if self.OperationTipController then
    self.OperationTipController:DeActivate()
    self.OperationTipController:Release()
    self.OperationTipController = nil
  end
end

function s_HD_HDHUD_HomeDecoration:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("RealtyFuncEntry", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.HomeDecoration
  })
  if not self.MobileOperationController then
    return
  end
  self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.HomeDecoration)
  self.MobileOperationController:Activate()
end

function s_HD_HDHUD_HomeDecoration:ReleaseMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

function s_HD_HDHUD_HomeDecoration:OnSystemFunctionActive(Params, SystemFunctionType)
  self.ParentSubModule:OpenWidget("UMG_RealtySystem_HUD_FuncEntry")
end

function s_HD_HDHUD_HomeDecoration:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ParentSubModule:CloseWidget("UMG_RealtySystem_HUD_FuncEntry")
end

return s_HD_HDHUD_HomeDecoration
