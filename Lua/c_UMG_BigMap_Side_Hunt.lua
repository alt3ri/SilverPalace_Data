local c_UMG_BigMap_Side_Hunt = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Hunt:OnInitialize_SubClass()
  self.HuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.HuntModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Hunt:OnInitialize_SubClass self.HuntModule is nil")
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Hunt:OnInitialize_SubClass NavModule is nil")
    return
  end
  self.NavSys = NavModule:GetSubModuleSystem("Navigation")
  if not self.NavSys then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Hunt:OnInitialize_SubClass self.NavSys is nil")
    return
  end
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Position_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("RichTxt_describe_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMap_Side_Hunt:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Hunt:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if not self.TagInfo then
    return
  end
  self.NodeID = self.HuntModule:GetNodeIDByTagInfo(TagInfo)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  local NodeCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, self.NodeID)
  local Text = NodeCfg and NodeCfg.CardNameID or ""
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", Text)
  self:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", 1010500017)
end

function c_UMG_BigMap_Side_Hunt:OnShow_SubClass()
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMap_Side_Hunt:DoTrackAfterTransmit()
end

function c_UMG_BigMap_Side_Hunt:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_Hunt:BindEvent_Btn_Right_Button_OnClicked()
  self:DoTrackAction()
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Hunt:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_Hunt:DoTrackAction()
  self.HuntModule:MapSideTrackHuntNode(self.TagInfo.TagID, self.NodeID)
end

return c_UMG_BigMap_Side_Hunt
