local Func = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterGameplay.ChallengeEndlessContent.lt_WP_WPG_EndlessStageData").Func
local MULTIREWARD_DUNGEON_TYPE = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Dungeon
local c_UMG_Dungeon_Popup_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Popup_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Slot_1_Txt_Magnification_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Slot_1_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Slot_1_CheckBox_Single_Img_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Slot_2_Txt_Magnification_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Slot_2_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Slot_2_CheckBox_Single_Img_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Slot_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Umg_MultipleReward_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Umg_MultipleReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.bIsSelMultiple = false
  self.System = self:GetSubModuleSystem("DungeonRewardConfirm")
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if self.MultiRewardActivityModule then
    self.MultiRewardActivityBindId = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  end
end

function c_UMG_Dungeon_Popup_New:OnUnInitialize()
  if self.MultiRewardActivityModule and self.MultiRewardActivityBindId then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.MultiRewardActivityBindId)
    self.MultiRewardActivityBindId = nil
  end
end

function c_UMG_Dungeon_Popup_New:OnShow()
  self:SetWidgetLuaBindingValue("Umg_MultipleReward_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010600080)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1010600081)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010610022)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1010610023)
  self:UpdateStaminaList()
  self:BindEvent_UMG_Popup_Slot_1_CheckBox_Single_ButtonClickedEvent()
  self.SingleCost = self.System:GetCost(false)
  self.MultipleCost = self.System:GetCost(true)
  self:SetWidgetLuaBindingValue("UMG_Popup_Slot_1_Txt_Magnification_Text", 1)
  self.MultiRewardRate = self.System:GetMultiRate()
  if self.System:GetCanbMulti() and self.MultiRewardRate > 1 then
    self:SetWidgetLuaBindingValue("UMG_Popup_Slot_2_Txt_Magnification_Text", self.MultiRewardRate)
    self:SetWidgetLuaBindingValue("UMG_Popup_Slot_2_Visibility", UE.ESlateVisibility.Visible)
  end
  self.OnStaminaChangeHandle = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnStaminaChange)
  self:OnStaminaChange(_SP.NetWork:GetStaminaCur())
end

function c_UMG_Dungeon_Popup_New:OnHidden()
  if self.OnStaminaChangeHandle then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaChangeHandle)
    self.OnStaminaChangeHandle = nil
  end
end

function c_UMG_Dungeon_Popup_New:OnStaminaChange()
  local bIsSingleEnough = self.System:GetbIsEnough(false)
  local bIsMultipleEnough = self.System:GetbIsEnough(true)
  if bIsSingleEnough then
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Slot_1_Txt_Content_Text", 1010610018, nil, string.format("%d", self.SingleCost))
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Slot_1_Txt_Content_Text", 1010610020, nil, string.format("%d", self.SingleCost))
  end
  if bIsMultipleEnough then
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Slot_2_Txt_Content_Text", 1010610019, nil, string.format("%d", self.MultipleCost), string.format("%d", self.MultiRewardRate))
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Slot_2_Txt_Content_Text", 1010610021, nil, string.format("%d", self.MultipleCost), string.format("%d", self.MultiRewardRate))
  end
end

function c_UMG_Dungeon_Popup_New:UpdateStaminaList()
  local CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  if not CurrencyController then
    return
  end
  local CurrencyInfoList = {
    {ItemID = 770003, bShowAddButton = true}
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.System:TryExitSystem()
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.System:TryAbandon()
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local StaminaCur = _SP.NetWork:GetStaminaCur()
  if self.bIsSelMultiple == false then
    if StaminaCur < self.SingleCost then
      self:ShowStaminaExchangePopup()
      return
    else
      self.System:TrySettlement(false)
    end
  elseif StaminaCur >= self.SingleCost and StaminaCur < self.MultipleCost then
    self:ShowStaminaExchangePopup()
    return
  else
    self.System:TrySettlement(true)
  end
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Slot_1_CheckBox_Single_ButtonClickedEvent()
  self:SwitchSelectMultiple(1)
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Slot_2_CheckBox_Single_ButtonClickedEvent()
  self:SwitchSelectMultiple(2)
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Slot_1_Btn_Dungeon_OnClicked()
  self:SwitchSelectMultiple(1)
end

function c_UMG_Dungeon_Popup_New:BindEvent_UMG_Popup_Slot_2_Btn_Dungeon_OnClicked()
  self:SwitchSelectMultiple(2)
end

function c_UMG_Dungeon_Popup_New:SwitchSelectMultiple(TargetMultipleIndex)
  self.bIsSelMultiple = 2 == TargetMultipleIndex
  self:SetWidgetLuaBindingValue("UMG_Popup_Slot_1_CheckBox_Single_Img_Select_Visibility", 1 == TargetMultipleIndex and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Hidden)
  self:SetWidgetLuaBindingValue("UMG_Popup_Slot_2_CheckBox_Single_Img_Select_Visibility", 2 == TargetMultipleIndex and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Hidden)
  self.WidgetBP.UMG_Popup_Slot_1:SetIsSelect(1 == TargetMultipleIndex)
  self.WidgetBP.UMG_Popup_Slot_2:SetIsSelect(2 == TargetMultipleIndex)
end

function c_UMG_Dungeon_Popup_New:ShowStaminaExchangePopup()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010600088)
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
    }, "StaminaExchangeUI")
  end
end

function c_UMG_Dungeon_Popup_New:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if 0 ~= ErrorCode or not Data then
    _SP.Logger.Log("c_UMG_Dungeon_Popup_New:OnMultiRewardActivityDataUpdate Callback returned empty data  MultiRewardActivityPlayType: ", tostring(MultiRewardActivityPlayType), "   TargetID: ", tostring(TargetID))
    return
  end
  local RequestDungeonTypeID
  if self.System and self.System.GetDungeonTypeInstID then
    RequestDungeonTypeID = self.System:GetDungeonTypeInstID()
  end
  if nil ~= TargetID and TargetID == RequestDungeonTypeID and MULTIREWARD_DUNGEON_TYPE == MultiRewardActivityPlayType then
    local CountType = Data.CountType
    local RemainCount = Data.bCountReady == true and Data.RemainCount or 0
    local MaxCount = Data.Count
    self:SetWidgetLuaBindingValue("Umg_MultipleReward_Text_Limited_Text", _SP.FormatMultiRewardActivityTips(CountType, RemainCount, MaxCount) or "")
    self:SetWidgetLuaBindingValue("Umg_MultipleReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_Dungeon_Popup_New
