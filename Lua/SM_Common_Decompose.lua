local SM_Common_Decompose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Decompose.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Decompose/SMC_Common_Decompose"):New()
SM_Common_Decompose.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Decompose/SL_Common_Decompose"):New()

function SM_Common_Decompose:OnConstruct(MainModuleConfig)
end

function SM_Common_Decompose:OnInitialize(MainModuleConfig)
  self.DecomposeSystem = self:GetDecomposeSystem()
end

function SM_Common_Decompose:OnUnInitialize()
end

function SM_Common_Decompose:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("error_code:%d, %s: %s", error_code, error_text, _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    if error_code == self.SubModuleConfig.SystemNotUnlockErrorCode then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.SystemLockedToastID)
    else
      PopupModule:ShowErrorCodeToast(error_code)
    end
  end
end

function SM_Common_Decompose:RegisterOnDecomposeResult(LuaObject, Callback, ...)
  return self.DecomposeSystem:RegisterOnDecomposeResult(LuaObject, Callback, ...)
end

function SM_Common_Decompose:UnRegisterOnDecomposeResult(BindID)
  self.DecomposeSystem:UnRegisterOnDecomposeResult(BindID)
end

function SM_Common_Decompose:GetDecomposeSystem()
  return self:GetSubModuleSystem("Decompose")
end

function SM_Common_Decompose:ReqDecompose(DecomposeType, DecomposeItems)
  self.DecomposeSystem:ReqDecompose(DecomposeType, DecomposeItems)
end

function SM_Common_Decompose:GetDecomposeItemsByFilterID(DecomposeType, BagFilterID)
  return self.DecomposeSystem:GetDecomposeItemsByFilterID(DecomposeType, BagFilterID)
end

function SM_Common_Decompose:CanDecompose(DecomposeType, DecomposeItem, bIgnoreLockState, bShowLog)
  return self.DecomposeSystem:CanDecompose(DecomposeType, DecomposeItem, bIgnoreLockState, bShowLog)
end

function SM_Common_Decompose:CanDisplayInDecomposeUI(DecomposeType, DecomposeItem, bShowLog)
  return self.DecomposeSystem:CanDisplayInDecomposeUI(DecomposeType, DecomposeItem, bShowLog)
end

function SM_Common_Decompose:CalculateDecomposeResult(DecomposeType, DecomposeItems)
  return self.DecomposeSystem:CalculateDecomposeResult(DecomposeType, DecomposeItems)
end

function SM_Common_Decompose:GetMaxDecomposeCount()
  return self.DecomposeSystem:GetMaxDecomposeCount()
end

return SM_Common_Decompose
