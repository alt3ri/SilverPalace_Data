local c_UMG_ActivityMultipleReward_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DynamicSlotWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/Shared/lt_CSM_AUI_DynamicSlotWidget")
local SelfHitTestInvisible = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed

function c_UMG_ActivityMultipleReward_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Btn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MultiRewardActivityUISystem = self:GetSubModuleSystem("MultiRewardActivityUISystem")
  self._BackgroundSlotWidget = DynamicSlotWidget.New(self, self.MultiRewardActivityUISystem)
  self.ActivityModule = self:GetOtherSubModule("Activity")
  self.TitleController = self.ViewModel:GetWidgetLuaObject("UMG_Activity_Common_Title")
  self.RewardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Reward)
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if self.MultiRewardActivityModule then
    self.MultiRewardDataBindID = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  end
end

function c_UMG_ActivityMultipleReward_Main:OnUnInitialize()
  self:_UnRegisterGoButtonRedDot()
  if self._BackgroundSlotWidget then
    self._BackgroundSlotWidget:Dispose()
    self._BackgroundSlotWidget = nil
  end
  if self.MultiRewardActivityModule and self.MultiRewardDataBindID then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.MultiRewardDataBindID)
    self.MultiRewardDataBindID = nil
  end
  self.MultiRewardActivityModule = nil
  self.TitleController = nil
  self.RewardController = nil
  self.MultiRewardActivityUISystem = nil
  self.ActivityModule = nil
end

function c_UMG_ActivityMultipleReward_Main:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Key_Console_WBPText", 1000001004)
  if self.ActivityModule then
    self.ActivityModule:OnOtherActivitySubSystemActive(0, self, true)
  end
  self:UpdateInfo()
end

function c_UMG_ActivityMultipleReward_Main:OnHidden()
  self:_UnRegisterGoButtonRedDot()
  if self._BackgroundSlotWidget then
    self._BackgroundSlotWidget:Clear()
  end
end

function c_UMG_ActivityMultipleReward_Main:UpdateInfo()
  if self._BackgroundSlotWidget then
    local Path = self.MultiRewardActivityUISystem and self.MultiRewardActivityUISystem:GetBackgroundWidgetPath()
    self._BackgroundSlotWidget:Set(self.WidgetBP.Slot_PoolBg, Path)
  end
  self:UpdateMultipleRewardInfo()
  local bRewardUpdated = false
  if self.RewardController and self.MultiRewardActivityUISystem then
    bRewardUpdated = self.RewardController:SetItemDataByActivityID(self.MultiRewardActivityUISystem:GetActivityID())
  end
  self.WidgetBP.UMG_Common_Reward:SetVisibility(bRewardUpdated and SelfHitTestInvisible or Collapsed)
  if not self.TitleController or not self.MultiRewardActivityUISystem then
    self:_UnRegisterGoButtonRedDot()
    return false
  end
  local ActivityData = self.MultiRewardActivityUISystem:GetActivityData()
  local bTitleUpdated = nil ~= ActivityData and self.TitleController:SetContentByActivityID(ActivityData.ActivityID)
  self.WidgetBP.UMG_Activity_Common_Title:SetVisibility(bTitleUpdated and SelfHitTestInvisible or Collapsed)
  local bHasJump = nil ~= ActivityData and nil ~= ActivityData.JumpSystemID and 0 ~= ActivityData.JumpSystemID
  if self.WidgetBP.UMG_Common_Btn then
    self.WidgetBP.UMG_Common_Btn:SetVisibility(bHasJump and UE.ESlateVisibility.Visible or Collapsed)
  end
  self:_RefreshGoButtonRedDot(bHasJump)
  return bTitleUpdated or false
end

function c_UMG_ActivityMultipleReward_Main:_RefreshGoButtonRedDot(bHasJump)
  local ActivityID = self.MultiRewardActivityUISystem and self.MultiRewardActivityUISystem:GetActivityID()
  local GoButton = self.WidgetBP.UMG_Common_Btn
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not (self.bIsShow and bHasJump and type(ActivityID) == "number" and not (ActivityID <= 0) and RedDotUIModule and GoButton) or not GoButton.UMG_Common_RedDot then
    self:_UnRegisterGoButtonRedDot()
    return
  end
  if self._GoButtonRedDotRegisterID and self._GoButtonRedDotActivityID == ActivityID and self._RedDotUIModule == RedDotUIModule then
    return
  end
  self:_UnRegisterGoButtonRedDot()
  self._GoButtonRedDotRegisterID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityCenter_Tab_Normal, GoButton.UMG_Common_RedDot, ActivityID)
  if self._GoButtonRedDotRegisterID then
    self._RedDotUIModule = RedDotUIModule
    self._GoButtonRedDotActivityID = ActivityID
  end
end

function c_UMG_ActivityMultipleReward_Main:_UnRegisterGoButtonRedDot()
  if self._GoButtonRedDotRegisterID and self._RedDotUIModule then
    self._RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._GoButtonRedDotRegisterID)
  end
  self._GoButtonRedDotRegisterID = nil
  self._GoButtonRedDotActivityID = nil
  self._RedDotUIModule = nil
end

function c_UMG_ActivityMultipleReward_Main:OnMultiRewardActivityDataUpdate()
  if self.MultiRewardActivityUISystem and self.MultiRewardActivityUISystem:GetActivityID() > 0 then
    self:UpdateMultipleRewardInfo()
  end
end

function c_UMG_ActivityMultipleReward_Main:UpdateMultipleRewardInfo()
  local RewardWidget = self.WidgetBP.Umg_Common_MultipleReward
  local Data = self.MultiRewardActivityUISystem and self.MultiRewardActivityUISystem:GetMultiRewardActivityData()
  local bCountReady = nil ~= Data and Data.bCountReady and nil ~= Data.RemainCount
  local Tips = ""
  if bCountReady then
    Tips = _SP.FormatMultiRewardActivityTips(Data.CountType, Data.RemainCount, Data.Count)
  end
  RewardWidget.Text_Limited:SetText(Tips)
  RewardWidget:SetVisibility(bCountReady and SelfHitTestInvisible or Collapsed)
end

function c_UMG_ActivityMultipleReward_Main:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  local ActivityID = self.MultiRewardActivityUISystem and self.MultiRewardActivityUISystem:GetActivityID()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule and type(ActivityID) == "number" and ActivityID > 0 then
    RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityCenter_Tab_Normal, {ActivityID})
  end
  if not self.ActivityModule or not self.MultiRewardActivityUISystem then
    return
  end
  local ActivityData = self.MultiRewardActivityUISystem:GetActivityData()
  if not (ActivityData and ActivityData.JumpSystemID) or 0 == ActivityData.JumpSystemID then
    return
  end
  if self.ActivityModule:CanExecuteActivityJump(ActivityData.ActivityID) then
    self.MultiRewardActivityUISystem:ExecuteActivityJump()
  end
end

return c_UMG_ActivityMultipleReward_Main
