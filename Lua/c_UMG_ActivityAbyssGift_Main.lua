local c_UMG_ActivityAbyssGift_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityAbyssGift_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Widget_Rewards_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_UnlockTips_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Text_Subtitle_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Btn_Chest_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Btn_Chest_Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StageItem_Img_Avatar_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_StageItem_Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ActivityModule = self:GetOtherSubModule("Activity")
  if not self.ActivityModule then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() ActivityModule is nil")
    return
  end
  self.ActivityExposureSystem = self:GetSubModuleSystem("ActivityExposureSystem")
  if not self.ActivityExposureSystem then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() ActivityExposureSystem is nil")
    return
  end
  self.ActivityTaskModule = self:GetOtherSubModule("ActivityTask")
  if not self.ActivityTaskModule then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() ActivityTaskModule is nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() RedDotUIModule is nil")
    return
  end
  self.UnlockTipsController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_UnlockTips)
  if not self.UnlockTipsController then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() UnlockTipsController is nil")
    return
  end
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  if not self.TitleController then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() TitleController is nil")
    return
  end
  self.BGController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Bg)
  if not self.BGController then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnInitialize() BGController is nil")
    return
  end
  self.ActivityTaskDataUpdateUIHandle = self.ActivityExposureSystem:RegisterActivityTaskDataUpdateUIDelegate(self, self.ActivityTaskDataUpdateUICallback)
  self.ActivityTaskRewardUIHandle = self.ActivityExposureSystem:RegisterActivityTaskRewardUIDelegate(self, self.ActivityTaskRewardUICallback)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Text_Info_Text", 1890000166)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_StageItem_Text_Subtitle_1_Text", 1890000163)
  self:SetWidgetLuaBindingLocalizedText("UMG_StageItem_Btn_Chest_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_UnlockTips_UMG_InputPrompt_WBPText", 1000001004)
end

function c_UMG_ActivityAbyssGift_Main:OnUnInitialize()
  if self.ActivityTaskDataUpdateUIHandle then
    self.ActivityExposureSystem:UnRegisterActivityTaskDataUpdateUIDelegate(self.ActivityTaskDataUpdateUIHandle)
    self.ActivityTaskDataUpdateUIHandle = nil
  end
  if self.ActivityTaskRewardUIHandle then
    self.ActivityExposureSystem:UnRegisterActivityTaskRewardUIDelegate(self.ActivityTaskRewardUIHandle)
    self.ActivityTaskRewardUIHandle = nil
  end
  if self.RedDotHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandle)
    self.RedDotHandle = nil
  end
end

function c_UMG_ActivityAbyssGift_Main:OnShow()
  self.ActivityModule:OnOtherActivitySubSystemActive(0, self, true)
  if not self:_RefreshActivityData() then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnShow() ActivityUIData is nil")
    return
  end
  if not self.MissionTab then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:OnShow() MissionTab is nil")
  end
  self:UpdateActivityAbyssGiftUIInfo()
  if self.BGController and self.BGController.CharacterInfoController then
    self.BGController.CharacterInfoController:PlayCharacterInfoInAnim("AbyssGift_In")
  end
end

function c_UMG_ActivityAbyssGift_Main:OnHidden()
  self:ResetParam()
end

function c_UMG_ActivityAbyssGift_Main:_RefreshActivityData()
  self.ActivityUIData = self.ActivityExposureSystem and self.ActivityExposureSystem.CurrentActivityUIData or nil
  if not self.ActivityUIData then
    return false
  end
  self.MissionTab = self.ActivityUIData.MissionTabs and self.ActivityUIData.MissionTabs[1] or nil
  return true
end

function c_UMG_ActivityAbyssGift_Main:ResetParam()
  self.RewardState = false
end

function c_UMG_ActivityAbyssGift_Main:_GetDisplayProgressCount()
  local TaskProgress = self.MissionTab and self.MissionTab.CurCount or 0
  if not self.ActivityExposureSystem then
    return TaskProgress
  end
  local AbyssEntranceType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssEntrance
  local LayerData = self.ActivityExposureSystem:GetExtraDataBySystemFunctionType(AbyssEntranceType)
  if LayerData and LayerData.bReady and LayerData.HighestLayer > 0 then
    return LayerData.HighestLayer
  end
  return TaskProgress
end

function c_UMG_ActivityAbyssGift_Main:UpdateActivityAbyssGiftUIInfo()
  if not self.ActivityUIData then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main:UpdateActivityAbyssGiftUIInfo() ActivityUIData is nil")
    return
  end
  if self.TitleController then
    self.TitleController:SetContent(self.ActivityUIData.Name, self.ActivityUIData.Desc, self.ActivityUIData.StartTime, self.ActivityUIData.EndTime, false)
  end
  if self.UnlockTipsController then
    self.UnlockTipsController:SetUnlockTipsData(self.ActivityUIData.ActivityID, true)
    local UnlockState = self.UnlockTipsController:CheckUnlockState()
    if UnlockState and UnlockState >= 3 then
      self.WidgetBinding.Widget_Rewards_ActiveWidgetIndex = 0
    else
      self.WidgetBinding.Widget_Rewards_ActiveWidgetIndex = 1
    end
  end
  if self.BGController then
    self.BGController:UpdateActivityAbyssGiftUIInfo()
  end
  if not self.MissionTab then
    return
  end
  local CurCount = self:_GetDisplayProgressCount()
  local MaxCount = self.MissionTab.MaxCount
  local CharacterID = self.MissionTab.CharacterID
  local CharacterName = self.PlayerDetailDataModule:GetCharacterNameFromTable(CharacterID)
  local StageDesc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1890000162), tostring(MaxCount), "<_H_Yellow34_A>" .. CharacterName .. "</>")
  self.WidgetBinding.UMG_StageItem_Text_Subtitle_Text = StageDesc
  if 0 == CurCount then
    self:SetWidgetLuaBindingLocalizedText("UMG_StageItem_Text_Subtitle_2_Text", 1890000164)
  else
    local ProgressDesc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1890000165), tostring(CurCount))
    self.WidgetBinding.UMG_StageItem_Text_Subtitle_2_Text = ProgressDesc
  end
  local bFinished = self.MissionTab.bFinished
  local bClaimed = self.MissionTab.bClaimed
  self.RewardState = false
  local RewardStateSwitcher = 1
  if bFinished then
    if bClaimed then
      RewardStateSwitcher = 2
    else
      RewardStateSwitcher = 0
      self.RewardState = true
    end
  end
  self:SetWidgetLuaBindingValue("UMG_StageItem_Btn_Chest_Switcher_State_ActiveWidgetIndex", RewardStateSwitcher)
  local Btn_Chest = self.WidgetBP.UMG_StageItem.Btn_Chest
  if self.RewardState then
    _SP.UIManager:SetNavigationContextId(Btn_Chest, 1, false, false, false, true)
  else
    _SP.UIManager:SetNavigationContextId(Btn_Chest, 0, false, false, false, true)
  end
  local CharacterHeadIcon = self.PlayerDetailDataModule:GetCharacterCardIconFromTable(CharacterID)
  self:LoadIcon(CharacterHeadIcon, self, self.OnLoadCharacterHeadIcon)
  if self.RedDotHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandle)
    self.RedDotHandle = nil
  end
  self.RedDotHandle = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityTask_Reward_Claimable, Btn_Chest.UMG_Common_RedDot, self.MissionTab.ActivityTaskID)
end

function c_UMG_ActivityAbyssGift_Main:OnLoadCharacterHeadIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_StageItem_Img_Avatar_SetBrushFromTexture", Texture)
end

function c_UMG_ActivityAbyssGift_Main:ActivityTaskDataUpdateUICallback(ActivityID, bRefreshAll)
  if not self:_RefreshActivityData() then
    return
  end
  self:UpdateActivityAbyssGiftUIInfo()
end

function c_UMG_ActivityAbyssGift_Main:ActivityTaskRewardUICallback(ActivityID)
  if not self:_RefreshActivityData() then
    return
  end
  self:UpdateActivityAbyssGiftUIInfo()
end

function c_UMG_ActivityAbyssGift_Main:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  self.ActivityExposureSystem:ExecuteActivityJump()
end

function c_UMG_ActivityAbyssGift_Main:BindEvent_UMG_StageItem_Btn_Chest_Btn_ClickArea_OnClicked()
  if not self.MissionTab or not self.RewardState then
    return
  end
  self.ActivityExposureSystem:RequestActivityTaskReward(self.MissionTab.ActivityTaskID)
end

return c_UMG_ActivityAbyssGift_Main
