local SM_Common_POIFlag = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_POIFlag.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_POIFlag/SMC_Common_POIFlag"):New()
SM_Common_POIFlag.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_POIFlag/SL_Common_POIFlag"):New()

function SM_Common_POIFlag:OnConstruct(MainModuleConfig)
end

function SM_Common_POIFlag:OnInitialize(MainModuleConfig)
end

function SM_Common_POIFlag:OnUnInitialize()
end

function SM_Common_POIFlag:SetStreamingEnabled(bEnable)
  if self.SubSystems and self.SubSystems.POIFlag then
    self.SubSystems.POIFlag:SetStreamingEnabled(bEnable)
  end
end

function SM_Common_POIFlag:SetAllPOIFlagVisible(bVisible)
  if self.SubSystems and self.SubSystems.POIFlag then
    self.SubSystems.POIFlag:SetAllPOIFlagVisible(bVisible)
  end
end

function SM_Common_POIFlag:HideAllPOIFlag()
  self:SetAllPOIFlagVisible(false)
end

function SM_Common_POIFlag:ShowAllPOIFlag()
  self:SetAllPOIFlagVisible(true)
end

function SM_Common_POIFlag:SetIgnoreRidingFlyCondition(bIgnore)
  if self.SubSystems and self.SubSystems.POIFlag then
    self.SubSystems.POIFlag:SetIgnoreRidingFlyCondition(bIgnore)
  end
end

return SM_Common_POIFlag
