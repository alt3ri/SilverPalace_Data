local c_UMG_ButlerRewardSweepMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ButlerRewardSweepMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("Panel_Tab_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1925100066)
  self.RewardSystem = self:GetSubModuleSystem("ButlerRewardSystem")
  if self.RewardSystem == nil then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepMain:OnInitialize RewardSystem is nil")
  end
  local butlerSystem = self.RewardSystem and self.RewardSystem:GetButlerSystem()
  if nil ~= butlerSystem and nil == self.DungeonSweepBindID then
    self.DungeonSweepBindID = butlerSystem:RegisterOnDungeonSweepDelegate(self, self.UpdateSweepCount)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_ButlerRewardSweepMain:OnUnInitialize()
  if self.RewardSystem ~= nil then
    local butlerSystem = self.RewardSystem:GetButlerSystem()
    if nil ~= butlerSystem and nil ~= self.DungeonSweepBindID then
      butlerSystem:UnRegisterOnDungeonSweepDelegate(self.DungeonSweepBindID)
      self.DungeonSweepBindID = nil
    end
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_ButlerRewardSweepMain:OnShow()
  self:AddSweepContentToMainPanel()
  self:UpdateSweepCount()
  if self.IconLoader and self.IconLoader.LoadIcon then
    self.IconLoader:LoadIcon("/Game/UI/Common/Atlas/Icon/Title/icon_title_house.icon_title_house", self, self.OnLoadTitleIcon)
  end
end

function c_UMG_ButlerRewardSweepMain:OnHidden()
end

function c_UMG_ButlerRewardSweepMain:OnLoadTitleIcon(Texture)
  if not Texture then
    return
  end
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Texture)
end

function c_UMG_ButlerRewardSweepMain:UpdateSweepCount()
  local RemainingCount = 0
  local RewardSystem = self:GetSubModuleSystem("ButlerRewardSystem")
  if nil ~= RewardSystem then
    RemainingCount = RewardSystem:GetSweepLeftCount()
  end
  local Remaining_Slot = self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.SPNamedSlot_Custom1
  Remaining_Slot:SetActiveByTag("Remaining_Count")
  Remaining_Slot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.HorizontalBox_Info:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local Remaining_CountUI = Remaining_Slot:GetActiveChildWidget()
  if not Remaining_CountUI then
    return
  end
  if Remaining_CountUI.Sw_Bg then
    Remaining_CountUI.Sw_Bg:SetActiveWidgetIndex(RemainingCount > 0 and 0 or 1)
  end
  if Remaining_CountUI.Text_Count then
    Remaining_CountUI.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1925100131), RemainingCount))
  end
end

function c_UMG_ButlerRewardSweepMain:AddSweepContentToMainPanel()
  if not self.ViewModel then
    return
  end
  self.ViewModel:OpenWidget("UMG_ButlerRewardSweepTab")
  local SweepTabController = self.ViewModel:GetWidgetLuaObject("UMG_ButlerRewardSweepTab")
  if not SweepTabController then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepMain:AddSweepContentToMainPanel SweepTabController is nil")
    return
  end
  self.ViewModel:OpenWidget("UMG_ButlerRewardSweepList")
  local SweepListController = self.ViewModel:GetWidgetLuaObject("UMG_ButlerRewardSweepList")
  if not SweepListController then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepMain:AddSweepContentToMainPanel SweepListController is nil")
    return
  end
  SweepListController:InitializeTab(SweepTabController.WidgetBP.CustomView_Tab)
  SweepTabController:AddContentToSlotPlay(SweepListController.WidgetBP, SweepListController.ControllerID)
  self:AddContentToMainPanel(SweepTabController.WidgetBP, SweepTabController.ControllerID)
end

function c_UMG_ButlerRewardSweepMain:AddContentToMainPanel(InWidget, ControllerID)
  if not InWidget then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepMain:AddContentToMainPanel() InWidget is nil")
    return
  end
  self.WidgetBP.Slot_Main:ClearChildren()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Main, self.WidgetBP, self.ControllerID, InWidget, ControllerID)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
end

function c_UMG_ButlerRewardSweepMain:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:CloseWidget(self.WidgetName)
end

return c_UMG_ButlerRewardSweepMain
