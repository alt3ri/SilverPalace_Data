local SM_Common_RomanticDateUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RomanticDateUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RomanticDateUI/SMC_Common_RomanticDateUI"):New()
SM_Common_RomanticDateUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RomanticDateUI/SL_Common_RomanticDateUI"):New()

function SM_Common_RomanticDateUI:OnInitialize(MainModuleConfig)
end

function SM_Common_RomanticDateUI:OnUnInitialize()
end

function SM_Common_RomanticDateUI:ExitTravelTogetherUI()
  local TravelTogetherSys = self:GetSubModuleSystem("TravelTogether")
  if TravelTogetherSys then
    TravelTogetherSys:ExitTravelTogetherUI()
  else
    _SP.Logger.LogError("[TravelTogetherUI] SM_Common_RomanticDateUI:ExitTravelTogetherUI TravelTogetherSys is nil")
  end
end

return SM_Common_RomanticDateUI
