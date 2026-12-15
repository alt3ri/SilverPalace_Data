local c_UMG_HorseRaceUI_RaceInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRaceUI_RaceInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_HandleKey_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Arrow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_RaceInfo_Reward_RichTxt_UnlockTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_Image_Border_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_NowProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_RaceType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_RaceName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Progress_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_RaceInfo_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Close_Btn_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_HandleKey_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.bindId1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_HorseRace_RaceInfo_Reward.UniFallView_RewardList.BP_OnEntryInitialized, self, self.RefreshRewards)
  self.bindId1_1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_HorseRace_RaceInfo_Reward.UniFallView_RewardList.BP_OnEntryReleased, self, self.RefreshRewardsReleased)
  self.HorseRaceTrackUISys = self:GetSubModuleSystem("HorseRaceTrackUISys")
  self.C_ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self:InitStaticTrans()
  self:InitializeIconLoader()
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.bindItem_RewardList_Click = {}
end

function c_UMG_HorseRaceUI_RaceInfo:OnUnInitialize()
  self:UnInitializeIconLoader()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1_1)
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
end

function c_UMG_HorseRaceUI_RaceInfo:OnShow()
  if self.HorseRaceTrackUISys:GetIsTaskTrack() then
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_Text", "1")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text", "/2")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_RaceInfo_Reward_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Common_Close_Btn_WidgetSwitcher_Btn_ActiveWidgetIndex", 0)
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_Text", "2")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text", "/3")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("UMG_Common_Close_Btn_WidgetSwitcher_Btn_ActiveWidgetIndex", 1)
    self:InitRewardsInfo()
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Arrow_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.ArrowColor[1])
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Border_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[1])
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.MaxProgressColor[1])
  self:InitUIInfo()
end

function c_UMG_HorseRaceUI_RaceInfo:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRace_Step_SPTextBlock_Title_Text", 1830900009)
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRace_RaceInfo_Reward_RichTxt_UnlockTitle_Text", 1830900006)
end

function c_UMG_HorseRaceUI_RaceInfo:InitUIInfo()
  local C_Info = self.HorseRaceTrackUISys:GetCliTrackInfoByCurID()
  if C_Info then
    if C_Info.TrackName then
      self:SetWidgetLuaBindingLocalizedText("TextBlock_RaceName_Text", C_Info.TrackName)
    else
      self:SetWidgetLuaBindingValue("TextBlock_RaceName_Text", "")
    end
    if C_Info.TrackDescribe then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", C_Info.TrackDescribe)
    else
      self:SetWidgetLuaBindingValue("RichTxt_describe_Text", "")
    end
    if C_Info.TrackTips then
      self:SetWidgetLuaBindingLocalizedText("TextBlock_RaceType_Text", C_Info.TrackTips)
    else
      self:SetWidgetLuaBindingValue("TextBlock_RaceType_Text", "")
    end
  end
end

function c_UMG_HorseRaceUI_RaceInfo:InitRewardsInfo()
  self.bindItem_RewardList_Click = {}
  local RewardTypeCount = 3
  self.P_HorseRaceTrackCurInfo, self.ClaimedRewardRank = self.HorseRaceTrackUISys:GetCurTrackRewardsInfo()
  if self.P_HorseRaceTrackCurInfo and self.P_HorseRaceTrackCurInfo.TrackType == _SP.DataManager.DataEnumTypeConfig.ETrackType.Task then
    RewardTypeCount = 1
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_RaceInfo_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_HorseRace_RaceInfo_Reward.UniFallView_RewardList:BP_SetListItems(RewardTypeCount)
end

function c_UMG_HorseRaceUI_RaceInfo:OnHidden()
  for _, v in pairs(self.bindItem_RewardList_Click) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItem_RewardList_Click = {}
end

function c_UMG_HorseRaceUI_RaceInfo:RefreshRewards(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local DescId = 1830900031
  if not self.P_HorseRaceTrackCurInfo then
    return
  end
  local RewardStrTab = {}
  if 1 == IndexNum then
    RewardStrTab = self.P_HorseRaceTrackCurInfo.Reward1st
    DescId = 1830900034
  elseif 2 == IndexNum then
    RewardStrTab = self.P_HorseRaceTrackCurInfo.Reward2nd
    DescId = 1830900035
  elseif 3 == IndexNum then
    RewardStrTab = self.P_HorseRaceTrackCurInfo.Reward3rd
    DescId = 1830900036
  end
  itemWidget.Switcher_Level:SetActiveWidgetIndex(itemIndex)
  local IsClaimed = IndexNum >= self.ClaimedRewardRank and self.ClaimedRewardRank > 0
  if IsClaimed then
    itemWidget.Switcher_BG:SetActiveWidgetIndex(1)
    itemWidget.UMG_Common_Item.Slot_State:SetActiveByTag("Received")
    DescId = 1830900031
  else
    itemWidget.Switcher_BG:SetActiveWidgetIndex(0)
    itemWidget.UMG_Common_Item.Slot_State:ClearChildWidgets()
  end
  local DescStr = _SP.MultiLanguageManager:GetLanguageTransData(DescId)
  itemWidget.Txt_BestScore:SetText(DescStr)
  local RewardId, RewardNumStr = self:GetBestRewardIdAndCountStr(RewardStrTab)
  if not RewardId or 0 == RewardId then
    return
  end
  itemWidget.UMG_Common_Item.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ItemInfo = self.C_ItemUITable[RewardId]
  if not ItemInfo then
    return
  end
  if ItemInfo.Rare and self.IconLoader then
    local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemInfo.Rare)
    self.IconLoader:LoadIcon(RarePath, self, self.OnRewardLoadIcon, "Img_Bg_Quality", itemIndex)
  end
  if ItemInfo.Icon and self.IconLoader then
    self.IconLoader:LoadIcon(ItemInfo.Icon, self, self.OnRewardLoadIcon, "Img_Item", itemIndex)
  end
  if "" ~= RewardNumStr then
    itemWidget.UMG_Common_Item.ItemContent.Txt_Num:SetText(RewardNumStr)
    itemWidget.UMG_Common_Item.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    itemWidget.UMG_Common_Item.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.bindItem_RewardList_Click[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_Click.OnClicked, self, self.OnClicked_RewardItem, itemIndex)
end

function c_UMG_HorseRaceUI_RaceInfo:RefreshRewardsReleased(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  if self.bindItem_RewardList_Click[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem_RewardList_Click[IndexNum])
    self.bindItem_RewardList_Click[IndexNum] = nil
  end
end

function c_UMG_HorseRaceUI_RaceInfo:GetBestRewardIdAndCountStr(RewardTab)
  local BestRare, BestRewardId = 0, 0
  local BestRewardCount = ""
  for i = 1, #RewardTab do
    local IdStr, NumStr = self:SplitRewardStrKeyValue(RewardTab[i])
    local IdNum = tonumber(IdStr)
    local RewardInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, IdNum)
    if RewardInfo and BestRare < RewardInfo.Rare then
      BestRare = RewardInfo.Rare
      BestRewardId = IdNum
      BestRewardCount = NumStr
    end
  end
  return BestRewardId, BestRewardCount
end

function c_UMG_HorseRaceUI_RaceInfo:SplitRewardStrKeyValue(rewardTabStr)
  local pos = string.find(rewardTabStr, "=")
  if pos then
    return string.sub(rewardTabStr, 1, pos - 1), string.sub(rewardTabStr, pos + 1)
  else
    return rewardTabStr, ""
  end
end

function c_UMG_HorseRaceUI_RaceInfo:OnClicked_RewardItem(delegateID, itemIndex)
  local IndexNum = itemIndex + 1
  local Popup = self:GetOtherSubModule("Popup")
  local PopupSystem
  if Popup then
    PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if not PopupSystem then
      return
    end
  else
    return
  end
  if not self.P_HorseRaceTrackCurInfo then
    return
  end
  local RewardStrTab = {}
  if 1 == IndexNum then
    RewardStrTab = self.P_HorseRaceTrackCurInfo.Reward1st
  elseif 2 == IndexNum then
    RewardStrTab = self.P_HorseRaceTrackCurInfo.Reward2nd
  elseif 3 == IndexNum then
    RewardStrTab = self.P_HorseRaceTrackCurInfo.Reward3rd
  end
  local ItemIdIntTab = {}
  local ItemNumList = {}
  local RewardLen = #RewardStrTab
  if RewardLen > 0 then
    for i = 1, RewardLen do
      local IdStr, NumStr = self:SplitRewardStrKeyValue(RewardStrTab[i])
      ItemIdIntTab[i] = tonumber(IdStr)
      ItemNumList[i] = tonumber(NumStr)
    end
  end
  local args = {
    ItemListIds = ItemIdIntTab,
    CurClickIndex = 1,
    ItemNumList = ItemNumList
  }
  PopupSystem:OnShowPropsTips(args, "c_UMG_HorseRaceUI_RaceInfo")
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  self.HorseRaceTrackUISys:TryExitSystem()
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_Common_Close_Btn_Back_btn_OnClicked()
  local SelectRaceTrackController = self.ViewModel:GetWidgetLuaObject("SelectRaceTrack")
  if SelectRaceTrackController then
    SelectRaceTrackController:SwitchToSelectUI()
  end
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_HorseRace_Step_Button_Click_OnClicked()
  self.HorseRaceTrackUISys:EnterHorseRaceRiderUI()
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_HorseRace_Step_Button_Click_OnPressed()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press)
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_HorseRace_Step_Button_Click_OnReleased()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press, 0, 1, 1)
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_HorseRace_Step_Button_Click_OnHovered()
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Border_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover)
end

function c_UMG_HorseRaceUI_RaceInfo:BindEvent_UMG_HorseRace_Step_Button_Click_OnUnhovered()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover, 0, 1, 1)
end

function c_UMG_HorseRaceUI_RaceInfo:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("c_UMG_HorseRaceUI_RaceInfo")
end

function c_UMG_HorseRaceUI_RaceInfo:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_HorseRaceUI_RaceInfo:OnRewardLoadIcon(image, varName, itemIndex)
  local Widget = self.WidgetBP.UMG_HorseRace_RaceInfo_Reward.UniFallView_RewardList:GetEntryWidgetFromItem(itemIndex)
  if Widget and image then
    if varName then
      Widget.UMG_Common_Item.ItemContent[varName]:SetBrushFromTexture(image)
    else
      Widget.UMG_Common_Item.ItemContent:SetBrushFromTexture(image)
    end
  end
end

function c_UMG_HorseRaceUI_RaceInfo:OnInputDeviceChanged(DeviceType)
  if not self.bIsShow then
    return
  end
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Arrow_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_HandleKey_Confirm_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Arrow_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_HandleKey_Confirm_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_HorseRaceUI_RaceInfo
