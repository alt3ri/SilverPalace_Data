local c_UMG_BigMap_Popup_HorseRace_Reward = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")
local Int2RewardKey = {
  [1] = "Reward1st",
  [2] = "Reward2nd",
  [3] = "Reward3rd"
}

function c_UMG_BigMap_Popup_HorseRace_Reward:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichTxt_UnlockTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichTxt_UnlockTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_UnlockTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_UnlockTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_RewardList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_RewardList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_RewardList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_RewardList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_LS_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    InputPrompt_LS_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    InputPrompt_LS_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    InputPrompt_LS_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_UnlockTitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    HighlightFrame_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightFrame_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HighlightFrame_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HighlightFrame_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("RichTxt_UnlockTitle_Text", 1830900006)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_LS_Txt_Key_Text", 1000001025)
  self.C_ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.RewardIDNumTable = {}
  self.RewardOnClickedBind = {}
  self.List_RewardItem = self.WidgetBP and self.WidgetBP.UniFallView_RewardList or nil
  if self.List_RewardItem then
    self.RewardListHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.List_RewardItem.BP_OnEntryInitialized, self, self.OnListRewardEntryInitialized)
    self.RewardListReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.List_RewardItem.BP_OnEntryReleased, self, self.OnListRewardEntryReleased)
  end
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnShow()
  if self.InputDeviceChangedHandle then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward:OnShow InputDeviceChangedHandle exist")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self.WidgetBinding.InputPrompt_LS_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.InputPrompt_LS_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.RewardListHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListHandle)
    self.RewardListHandle = nil
  end
  if self.RewardListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListReleasedHandle)
    self.RewardListReleasedHandle = nil
  end
  for _, v in pairs(self.RewardOnClickedBind or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RewardOnClickedBind = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  self:RefreshTrackInfo()
  if self.List_RewardItem then
    self.List_RewardItem:BP_SetListItems(3)
  end
end

function c_UMG_BigMap_Popup_HorseRace_Reward:RefreshTrackInfo()
  if not self.TagInfo then
    return
  end
  local HorseRaceSubModule = self:GetOtherSubModule("HorseRace")
  local NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local HorseRacingNPCTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRacingNPCTemplate)
  local HorseRaceTrackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack)
  if not (HorseRaceSubModule and NPCTable and HorseRacingNPCTemplate) or not HorseRaceTrackTable then
    return
  end
  local TemplateID = NPCTable[self.TagInfo.TagID] and NPCTable[self.TagInfo.TagID].TemplateID
  local TemplateRow = TemplateID and HorseRacingNPCTemplate[TemplateID] or nil
  if not TemplateRow then
    return
  end
  self.RacingTrackID = TemplateRow.RacingTrackID
  self.HorseRaceTrackInfo = HorseRaceTrackTable[self.RacingTrackID]
  self.RaceData = HorseRaceSubModule.GetTrackInfoConst and HorseRaceSubModule:GetTrackInfoConst(self.RacingTrackID) or nil
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnListRewardEntryInitialized(delegateID, itemIndex, itemWidget)
  local Index = itemIndex + 1
  if not (itemWidget and self.HorseRaceTrackInfo) or not self.RaceData then
    return
  end
  local RewardIDNumTable = {}
  local RewardList = self.HorseRaceTrackInfo[Int2RewardKey[Index]] or {}
  for k, v in pairs(RewardList) do
    local RewardID, RewardNum = v:match("^(.-)=(.*)$")
    RewardIDNumTable[k] = {
      ID = tonumber(RewardID),
      Num = tonumber(RewardNum)
    }
  end
  local DescId = 0
  if 1 == Index then
    DescId = 1830900034
  elseif 2 == Index then
    DescId = 1830900035
  elseif 3 == Index then
    DescId = 1830900036
  end
  itemWidget.Switcher_Level:SetActiveWidgetIndex(itemIndex)
  if #RewardIDNumTable > 0 then
    local ShowRewardIDNum = RewardIDNumTable[1]
    local ItemInfo = self.C_ItemUITable[ShowRewardIDNum.ID]
    if ItemInfo then
      if ItemInfo.Rare and self.IconLoader then
        local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemInfo.Rare)
        self.IconLoader:LoadIcon(RarePath, self, self.OnListLoadIcon, self.List_RewardItem, itemIndex, "Img_Bg_Quality")
      end
      if ItemInfo.Icon and self.IconLoader then
        self.IconLoader:LoadIcon(ItemInfo.Icon, self, self.OnListLoadIcon, self.List_RewardItem, itemIndex, "Img_Item")
      end
    end
    if ShowRewardIDNum.Num > 0 then
      itemWidget.UMG_Common_Item.ItemContent.Txt_Num:SetText(tostring(ShowRewardIDNum.Num))
      itemWidget.UMG_Common_Item.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      itemWidget.UMG_Common_Item.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.RewardIDNumTable[Index] = RewardIDNumTable
  local ClaimedRewardRank = 0
  for _, RewardType in pairs(self.RaceData.claimed_reward or {}) do
    if RewardType > 0 and (0 == ClaimedRewardRank or RewardType < ClaimedRewardRank) then
      ClaimedRewardRank = RewardType
    end
  end
  if Index >= ClaimedRewardRank and ClaimedRewardRank > 0 then
    itemWidget.Switcher_BG:SetActiveWidgetIndex(1)
    itemWidget.UMG_Common_Item.Slot_State:SetActiveByTag("Received")
    DescId = 1830900031
  else
    itemWidget.Switcher_BG:SetActiveWidgetIndex(0)
    itemWidget.UMG_Common_Item.Slot_State:ClearChildWidgets()
  end
  local DescStr = _SP.MultiLanguageManager:GetLanguageTransData(DescId)
  itemWidget.Txt_BestScore:SetText(DescStr)
  itemWidget.UMG_Common_Item.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.RewardOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardOnClickedBind[Index])
  end
  self.RewardOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_Click.OnClicked, self, self.OnClicked_RewardItem, Index)
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnListRewardEntryReleased(delegateID, itemIndex, itemWidget)
  local Index = itemIndex + 1
  if self.RewardOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardOnClickedBind[Index])
    self.RewardOnClickedBind[Index] = nil
  end
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnClicked_RewardItem(delegateID, Index)
  self:OnClickedRewardItem(self.RewardIDNumTable[Index], 1)
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnClickedRewardItem(RewardIDNumTable, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local Len = RewardIDNumTable and #RewardIDNumTable or 0
  if Len <= 0 then
    return
  end
  local ItemListIdsV = {}
  local ItemNumListV = {}
  local bHasAllNum = true
  for i = 1, Len do
    ItemListIdsV[i] = RewardIDNumTable[i].ID
    if bHasAllNum and RewardIDNumTable[i].Num and RewardIDNumTable[i].Num > 0 then
      ItemNumListV[i] = RewardIDNumTable[i].Num
    else
      bHasAllNum = false
    end
  end
  local args = {ItemListIds = ItemListIdsV, CurClickIndex = Index}
  if bHasAllNum then
    args.ItemNumList = ItemNumListV
  end
  self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

function c_UMG_BigMap_Popup_HorseRace_Reward:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index)
  if not ImgWidget then
    return
  end
  ImgWidget.UMG_Common_Item.ItemContent[WidgetName]:SetBrushFromTexture(Texture, false)
end

return c_UMG_BigMap_Popup_HorseRace_Reward
