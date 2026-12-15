local c_UMG_BigMap_Popup_AbyssProgress = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_AbyssProgress:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CurrentProgress_StarNum_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrentProgress_StarNum_WidgetSwitcher_Current_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CurrentProgress_StarNum_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrentProgress_Hierarchy_Text_Hierarchy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrentProgress_Hierarchy_WidgetSwitcher_Current_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CurrentProgress_Hierarchy_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_0_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_BigMap_Popup_AbyssProgress:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if not self.TagInfo then
    return
  end
end

function c_UMG_BigMap_Popup_AbyssProgress:OnUnInitialize()
end

function c_UMG_BigMap_Popup_AbyssProgress:OnShow()
  local AbyssModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress:OnShow, AbyssSystem is nil")
    self:SetWidgetLuaBindingValue("VerticalBox_0_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local CurrentRotationAbyssID = AbyssModule:GetActiveRotationAbyssID()
  if not CurrentRotationAbyssID then
    _SP.Logger.Log("c_UMG_BigMap_Popup_AbyssProgress:OnShow, CurrentRotationAbyssID is nil")
    self:SetWidgetLuaBindingValue("VerticalBox_0_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.AbyssInfo = AbyssModule:GetAbyssInfoByID(CurrentRotationAbyssID)
  if not self.AbyssInfo then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress:OnShow, AbyssInfo is nil, AbyssID=%s", tostring(CurrentRotationAbyssID))
    self:SetWidgetLuaBindingValue("VerticalBox_0_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("VerticalBox_0_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:InitAbyssStar()
  self:InitAbyssProgress()
end

function c_UMG_BigMap_Popup_AbyssProgress:OnHidden()
end

function c_UMG_BigMap_Popup_AbyssProgress:InitAbyssStar()
  self:SetWidgetLuaBindingValue("CurrentProgress_StarNum_WidgetSwitcher_Current_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("CurrentProgress_StarNum_Text_Title_Text", 1880000189)
  if self.AbyssInfo then
    local MaxStar = _SP.SPUtil.CountTableNum(self.AbyssInfo.LayerList) * 3
    self:SetWidgetLuaBindingValue("CurrentProgress_StarNum_Text_Num_Text", string.format("%d/%d", self.AbyssInfo.StarTotal, MaxStar))
  end
end

function c_UMG_BigMap_Popup_AbyssProgress:InitAbyssProgress()
  self:SetWidgetLuaBindingValue("CurrentProgress_Hierarchy_WidgetSwitcher_Current_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingLocalizedText("CurrentProgress_Hierarchy_Text_Title_Text", 1880000190)
  if self.AbyssInfo then
    local CurrentLevel = _SP.SPUtil.CountTableNum(self.AbyssInfo.LayerList)
    for Index, v in pairs(self.AbyssInfo.LayerList) do
      if not v.bPassed then
        CurrentLevel = Index
        break
      end
    end
    local C_AbyssData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, self.AbyssInfo.ID)
    if C_AbyssData then
      local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1880000191), _SP.MultiLanguageManager:GetLanguageTransData(C_AbyssData.AbyssName), CurrentLevel)
      self:SetWidgetLuaBindingValue("CurrentProgress_Hierarchy_Text_Hierarchy_Text", Text)
    else
      _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress:InitAbyssProgress, C_AbyssData is nil, AbyssID=%s", tostring(self.AbyssInfo.ID))
      return
    end
  end
end

return c_UMG_BigMap_Popup_AbyssProgress
