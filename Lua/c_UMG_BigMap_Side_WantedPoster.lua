local c_UMG_BigMap_Side_WantedPoster = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")
local RequestActitiyWantedPosterID = 101

function c_UMG_BigMap_Side_WantedPoster:OnInitialize_SubClass()
  self.NPCTable = nil
  self.NPCInfo = nil
  self.MultiRewardActivityData = nil
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
end

function c_UMG_BigMap_Side_WantedPoster:OnUnInitialize_SubClass()
  self.NPCTable = nil
  self.NPCInfo = nil
  self.MultiRewardActivityData = nil
  if self.MultipleRewardWidget then
    self.WidgetBP.Overlay_BottomInfo_1:ClearChildren()
    self.MultipleRewardWidget = nil
  end
end

function c_UMG_BigMap_Side_WantedPoster:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_WantedPoster:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self.OnMultiRewardActivityDataBindID = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  self.MultiRewardActivityModule:RequestMultiRewardActivityData(_SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted, RequestActitiyWantedPosterID)
  if self.MultipleRewardWidget then
    self.MultipleRewardWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local MapID = self.NPCTable and self.NPCTable[self.TagInfo.TagID] and self.NPCTable[self.TagInfo.TagID].MapID or nil
  if MapID then
    self:SetPositionText(MapID)
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if FuncNpcInfoSystem and self.TagInfo then
    self.NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(self.TagInfo.TagID)
    if self.NPCInfo then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
    end
  end
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  local TransmitID = self:GetNPCTransmitID(self.TagInfo.TagID)
  if TransmitID then
    self:SetupTransmitButton_Default(TransmitID)
  end
  self:UpdateActivityTips()
end

function c_UMG_BigMap_Side_WantedPoster:DoTrackAfterTransmit()
  if not self.TagInfo then
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_WantedPoster:OnHidden_SubClass()
  self.NPCInfo = nil
  if self.OnMultiRewardActivityDataBindID then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.OnMultiRewardActivityDataBindID)
  end
  self.OnMultiRewardActivityDataBindID = nil
end

function c_UMG_BigMap_Side_WantedPoster:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  if NavPointInfo then
    NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
    self:CloseSidePanel()
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_WantedPoster:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_WantedPoster:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if not MultiRewardActivityPlayType or MultiRewardActivityPlayType ~= _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted then
    return
  end
  self.MultiRewardActivityData = nil
  if ErrorCode and 0 == ErrorCode and Data then
    self.MultiRewardActivityData = Data
  end
  self:UpdateActivityTips()
end

function c_UMG_BigMap_Side_WantedPoster:UpdateActivityTips()
  if not self.MultipleRewardWidget then
    self.MultipleRewardWidget = self.WidgetBP:CreateActivityTips(self.WidgetBP.Overlay_BottomInfo_1)
  end
  if not self.MultipleRewardWidget then
    return
  end
  self.MultipleRewardWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.MultiRewardActivityData then
    return
  end
  self.MultipleRewardWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowStr = _SP.FormatMultiRewardActivityTips(self.MultiRewardActivityData) or ""
  self.MultipleRewardWidget.Text_Limited:SetText(ShowStr)
end

function c_UMG_BigMap_Side_WantedPoster:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_WantedPoster:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_WantedPoster:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_WantedPoster
