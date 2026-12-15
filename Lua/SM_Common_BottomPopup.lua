local SM_Common_BottomPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BottomPopup.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BottomPopup/SMC_Common_BottomPopup"):New()
SM_Common_BottomPopup.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BottomPopup/SL_Common_BottomPopup"):New()

function SM_Common_BottomPopup:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "BottomPopup")
end

function SM_Common_BottomPopup:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_BottomPopup:OnSubModuleActive(WaitingList)
  self:OpenWidget("UMG_BottomPopupPanel")
end

function SM_Common_BottomPopup:OnSubModuleClear(WaitingList)
  self:CloseWidget("UMG_BottomPopupPanel")
end

function SM_Common_BottomPopup:OnSystemActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  for _, v in pairs(Params.ActiveParams) do
    self:PushNewTip(v)
  end
end

function SM_Common_BottomPopup:NeedAutoTickSystem()
  return true
end

function SM_Common_BottomPopup:PushNewTip(Info)
  local BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  BottomPopupSystem:PushNewTip(Info)
end

function SM_Common_BottomPopup:RegisterOnTipShow(LuaObject, Callback)
  local BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  return BottomPopupSystem:RegisterOnTipShow(LuaObject, Callback)
end

function SM_Common_BottomPopup:UnRegisterOnTipShow(Handle)
  local BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  BottomPopupSystem:UnRegisterOnTipShow(Handle)
end

function SM_Common_BottomPopup:GMPushNewPOITips(TextID, Num)
  local BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  for i = 1, Num do
    local Info = {
      TipType = self.SubModuleConfig.BottomPopupType.POIExit,
      Data = {TextID = TextID}
    }
    BottomPopupSystem:PushNewTip(Info)
  end
end

function SM_Common_BottomPopup:GMPushNewAirWallTips(TextID, Num)
  local BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  for i = 1, Num do
    local Info = {
      TipType = self.SubModuleConfig.BottomPopupType.MapBoundary,
      Data = {TextID = TextID}
    }
    BottomPopupSystem:PushNewTip(Info)
  end
end

return SM_Common_BottomPopup
