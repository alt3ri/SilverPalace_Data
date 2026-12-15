local SM_Common_StreetRestorationPopupUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StreetRestorationPopupUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StreetRestorationPopupUI/SMC_Common_StreetRestorationPopupUI"):New()
SM_Common_StreetRestorationPopupUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StreetRestorationPopupUI/SL_Common_StreetRestorationPopupUI"):New()

function SM_Common_StreetRestorationPopupUI:OnInitialize(MainModuleConfig)
end

function SM_Common_StreetRestorationPopupUI:OnUnInitialize()
end

function SM_Common_StreetRestorationPopupUI:ExitStreetRestorationPopupUISystem()
  local System = self:GetSubModuleSystem("MainSystem")
  if not System then
    return
  end
  System:CloseStreetRestorationPopupUIWidget()
end

return SM_Common_StreetRestorationPopupUI
