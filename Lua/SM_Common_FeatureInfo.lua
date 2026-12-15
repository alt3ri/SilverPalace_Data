local SM_Common_FeatureInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_FeatureInfo.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FeatureInfo/SMC_Common_FeatureInfo"):New()
SM_Common_FeatureInfo.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FeatureInfo/SL_Common_FeatureInfo"):New()

function SM_Common_FeatureInfo:OnConstruct(MainModuleConfig)
end

function SM_Common_FeatureInfo:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "FeatureInfo")
end

function SM_Common_FeatureInfo:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_FeatureInfo:ShowFeatureInfo(featureID)
  local featureInfo = self:GetFeatureInfo(featureID)
  if not featureInfo then
    return
  end
  local DetailsController = self:GetViewModel():GetWidgetLuaObject("UMG_Common_Popup_Details")
  if DetailsController then
    DetailsController:ShowFeatureInfoUI(featureID)
  end
end

function SM_Common_FeatureInfo:GetFeatureInfo(featureID)
  local featureSystem = self:GetSubModuleSystem("FeatureInfo")
  if not featureSystem then
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(featureSystem:GetFeatureInfo(featureID))
end

return SM_Common_FeatureInfo
