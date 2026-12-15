local c_UMG_HorseRaceUI_SelectRaceTrack_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnInitialize(waitingList)
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_StartPoint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_StartPointTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CircleTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRich_Circle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_Title_Title_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_TrackList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_SPTextBlock_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_BestScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Overlay_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Arrow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_Step_Image_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_HandleKey_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Border_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_SPTextBlock_NowProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Progress_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRaceUI_RaceInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_Image_Medal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_Image_Medal_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_HorseRace_BestScore_Image_GLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_BestScore_Image_GLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_BestScore_SPTextBlock_BestScore_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_Overlay_KeyTips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_BigMap_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_RaceTrack_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_RaceTrack_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_SPTextBlock_BestScoreTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Light_Load_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Map_Overlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_TrackList_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_HandleKey_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HorseRaceTrackUISys = self:GetSubModuleSystem("HorseRaceTrackUISys")
  self.BindItemReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_TrackList.BP_OnEntryReleased, self, self.OnReleasedListItems)
  self.BindItemInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_TrackList.BP_OnEntryInitialized, self, self.RefreshListItems)
  self.ItemAttachHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_TrackList.BP_OnItemAttached, self, self.RefreshSelectedItem)
  self:InitializeIconLoader()
  local ConfirmRaceTrackController = self.ViewModel:GetWidgetLuaObject("ConfirmRaceTrack")
  if ConfirmRaceTrackController then
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_HorseRaceUI_RaceInfo, self.WidgetBP, self.ControllerID, ConfirmRaceTrackController.WidgetBP, ConfirmRaceTrackController.ControllerID, nil, false)
  end
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.BindTab_ItemListChild = {}
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnUnInitialize()
  if self.BindItemReleased then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindItemReleased)
    self.BindItemReleased = nil
  end
  if self.BindItemInitialized then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindItemInitialized)
    self.BindItemInitialized = nil
  end
  if self.ItemAttachHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemAttachHandle)
    self.ItemAttachHandle = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self:UnInitializeIconLoader()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnShow()
  local IsTaskTrack = self.HorseRaceTrackUISys:GetIsTaskTrack()
  if not IsTaskTrack then
    self.popup = self:GetOtherSubModule("Popup")
    if self.popup then
      self.popup:OnCreateCurrencyWidget(self.WidgetName)
      self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
    else
      _SP.Logger.LogError("c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnShow popup is nil")
    end
  end
  local IsSecondUI = self.HorseRaceTrackUISys:GetIsSecondUI()
  if IsSecondUI then
    self:PlayAnimation("TaskMode_In")
    self.ViewModel:OpenWidget("ConfirmRaceTrack")
    self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_RaceInfo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  self:InitStaticTrans()
  if IsTaskTrack then
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text", "/2")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Image_TrackList_Bg_Visibility", UE.ESlateVisibility.Collapsed)
    self.ViewModel:OpenWidget("ConfirmRaceTrack")
    self:SwitchUIVisi(true)
    self:PlayAnimation("TaskMode_In")
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text", "/3")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Image_TrackList_Bg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local IsJumpActive = self.HorseRaceTrackUISys:GetIsJumpActive()
    if IsJumpActive then
      self:UpdateCurTrackImg()
      self.ViewModel:OpenWidget("ConfirmRaceTrack")
      self:SwitchUIVisi(true)
      self:PlayAnimation("Switch_To_Info")
    else
      self:SwitchUIVisi(false)
      self:PlayAnimation("TrackList_In")
    end
    local TrackCount = self.HorseRaceTrackUISys:GetTrackCount()
    local _, CurTrackIndex = self.HorseRaceTrackUISys:GetTrackIndexN()
    self.bInitTrackList = true
    self.WidgetBP.CircleView_TrackList:BP_SetListItems(TrackCount)
    self.bInitTrackList = false
    self.WidgetBP.CircleView_TrackList:SetAttachedItemByIndex(CurTrackIndex - 1)
    self.WidgetBP.CircleView_TrackList:BP_SetSelectedItem(CurTrackIndex - 1)
    local SelectedItemWidget = self.WidgetBP.CircleView_TrackList:GetEntryWidgetFromItem(CurTrackIndex - 1)
    if SelectedItemWidget then
      self:RefreshSelectedItem(nil, CurTrackIndex - 1, SelectedItemWidget)
    else
      self.ViewModel:StartTimer_Callback(0.1, self, self.TryRefreshInitialSelectedItem, {CurTrackIndex, 1})
    end
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Arrow_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.ArrowColor[1])
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Border_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_Title_Title_Name_Text", 1830900001)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_StartPointTips_Text", 1830900012)
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRace_Step_SPTextBlock_Title_Text", 1830900008)
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRace_BestScore_SPTextBlock_BestScoreTips_Text", 1830900005)
  self.ItemTrans_NumOfTurns = _SP.MultiLanguageManager:GetLanguageTransData(1830900007)
  self.ItemTrans_BestScore = _SP.MultiLanguageManager:GetLanguageTransData(1830900005)
  self.ItemTrans_AnimUnlock = _SP.MultiLanguageManager:GetLanguageTransData(1830900010)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnHidden()
  if self.popup and self.bindCurrencyCreateHandle then
    if self.UMG_Common_CurrencyList then
      self.popup:GetViewModel():CloseWidgetByID(self.UMG_Common_CurrencyList.ControllerID)
      self.UMG_Common_CurrencyList = nil
    end
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:SwitchUIVisi(IsConfirmUI, IsPlayAnim)
  if IsConfirmUI then
    self.HorseRaceTrackUISys:SetIsSecondUI(true)
    self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_RaceInfo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Overlay_StartPoint_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CircleTips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Visibility", UE.ESlateVisibility.Collapsed)
    if not IsPlayAnim then
      self:SetWidgetLuaBindingValue("Overlay_TrackList_Visibility", UE.ESlateVisibility.Collapsed)
    end
    local TempStr = ""
    local _, CurIndexN = self.HorseRaceTrackUISys:GetTrackIndexN()
    local C_TrackInfo = self.HorseRaceTrackUISys:GetCliTrackInfoByIndexN(CurIndexN)
    if C_TrackInfo and C_TrackInfo.TrackRoundCount then
      TempStr = tostring(C_TrackInfo.TrackRoundCount)
    end
    local TempStrTab = {
      self.ItemTrans_NumOfTurns,
      "<_N_Highlight48>",
      TempStr,
      "</>"
    }
    TempStr = table.concat(TempStrTab)
    TempStr = _SP.RichTextUtil.TryRichTextConversation(TempStr)
    self:SetWidgetLuaBindingValue("SPRich_Circle_Text", TempStr)
    self:ShowCurBestScoreInfo(true)
  else
    self.HorseRaceTrackUISys:SetIsSecondUI(false)
    self:SetWidgetLuaBindingValue("Overlay_TrackList_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_Text", "1")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover, 0, 1, 1)
    self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press, 0, 1, 1)
    if not IsPlayAnim then
      self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_RaceInfo_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Overlay_StartPoint_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CircleTips_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:ShowCurBestScoreInfo(false)
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:InitTrackImgLocation()
  local _, CurIndexN = self.HorseRaceTrackUISys:GetTrackIndexN()
  local C_TrackInfo = self.HorseRaceTrackUISys:GetCliTrackInfoByIndexN(CurIndexN)
  if not C_TrackInfo then
    return
  end
  local StartPointSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Overlay_StartPoint)
  if StartPointSlot and C_TrackInfo.StartPointUILocation then
    StartPointSlot:SetPosition(UE.FVector2D(C_TrackInfo.StartPointUILocation[1], C_TrackInfo.StartPointUILocation[2]))
  end
  local Img_RanceTrackSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Image_RaceTrack)
  local Img_RanceTrackVXSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Image_RaceTrack_VX)
  if C_TrackInfo.TrackMapUILocation then
    if Img_RanceTrackSlot then
      Img_RanceTrackSlot:SetPosition(UE.FVector2D(C_TrackInfo.TrackMapUILocation[1], C_TrackInfo.TrackMapUILocation[2]))
    end
    if Img_RanceTrackVXSlot then
      Img_RanceTrackVXSlot:SetPosition(UE.FVector2D(C_TrackInfo.TrackMapUILocation[1], C_TrackInfo.TrackMapUILocation[2]))
    end
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:SwitchToConfirmUI()
  self.ViewModel:OpenWidget("ConfirmRaceTrack")
  self:PlayAnimation("Switch_To_Info")
  self:SwitchUIVisi(true, true)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:SwitchToSelectUI()
  self.ViewModel:CloseWidget("ConfirmRaceTrack")
  self:PlayAnimation("Switch_To_TrackList")
  self:SwitchUIVisi(false, true)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:Switch_To_Info_OnAnimationEnd()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:Switch_To_TrackList_OnAnimationEnd()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:RefreshListItems(delegateID, itemIndex, itemWidget)
  local IndexN = itemIndex + 1
  local PreTrackIndex, CurTrackIndex = self.HorseRaceTrackUISys:GetTrackIndexN()
  local IsSelectedItem = CurTrackIndex == IndexN
  local IsUnlocked = self.HorseRaceTrackUISys:IsTrackUnlockedByIndexN(IndexN)
  local TempStr = ""
  if not IsSelectedItem then
    if PreTrackIndex ~= IndexN then
      itemWidget.SizeBox_Root:SetWidthOverride(642)
      itemWidget.SizeBox_Root:SetHeightOverride(258)
      itemWidget.Image_Icon_UnLock:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if IsUnlocked then
      itemWidget.Image_Icon_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      itemWidget.Image_Icon_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    itemWidget.Overlay_Point_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Overlay_Point_Unselected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Overlay_Circle:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Image_Select_Frame:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Mat_ItemTrackImg = itemWidget.Image_RaceTrack:GetDynamicMaterial()
    if Mat_ItemTrackImg then
      Mat_ItemTrackImg:SetScalarParameterValue("Desaturation", 1)
    end
  end
  local C_TrackInfo = self.HorseRaceTrackUISys:GetCliTrackInfoByIndexN(IndexN)
  if C_TrackInfo.TrackName then
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(C_TrackInfo.TrackName)
  end
  itemWidget.SPTextBlock_RaceTrackName:SetText(TempStr)
  if C_TrackInfo.TrackItemMap then
    self.IconLoader:LoadIcon(C_TrackInfo.TrackItemMap, self, self.OnLoadedItemBg, itemIndex)
  end
  if IsUnlocked then
    if C_TrackInfo.TrackRoundCount then
      TempStr = tostring(C_TrackInfo.TrackRoundCount)
    end
    itemWidget.SPTextBlock_CircleTips:SetText(self.ItemTrans_NumOfTurns)
    itemWidget.SPTextBlock_Circle:SetText(TempStr)
    if not IsSelectedItem then
      local SlateColorHere = UE.FSlateColor()
      SlateColorHere.SpecifiedColor = itemWidget.BestScoreTextColor[2]
      itemWidget.SPTextBlock_BestScore:SetColorAndOpacity(SlateColorHere)
    end
    itemWidget.Image_Medal:SetVisibility(UE.ESlateVisibility.Collapsed)
    local ScoreIconPath, TimeScoreText = self.HorseRaceTrackUISys:GetItemScoreLvIconAndScoreText(IndexN)
    if ScoreIconPath then
      self.IconLoader:LoadIcon(ScoreIconPath, self, self.OnLoadedItemScoreIcon, itemIndex)
    end
    itemWidget.SPTextBlock_BestScoreTips:SetText(self.ItemTrans_BestScore)
    itemWidget.SPTextBlock_BestScore:SetText(TimeScoreText)
    itemWidget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
  else
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(C_TrackInfo.TrackUnlockTips)
    itemWidget.SPTextBlock_LockTips:SetText(TempStr)
    itemWidget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
  end
  self.BindTab_ItemListChild[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Track.OnClicked, self, self.OnClickItem, itemIndex)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnReleasedListItems(delegateID, itemIndex, itemWidget)
  if self.BindTab_ItemListChild[itemIndex + 1] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[itemIndex + 1])
    self.BindTab_ItemListChild[itemIndex + 1] = nil
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnClickItem(delegateID, itemIndex)
  self.WidgetBP.CircleView_TrackList:SetAttachedItemByIndex(itemIndex)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:TryRefreshInitialSelectedItem(CurTrackIndex, RetryCount)
  if not CurTrackIndex or CurTrackIndex <= 0 then
    return
  end
  local ItemIndex = CurTrackIndex - 1
  self.WidgetBP.CircleView_TrackList:SetAttachedItemByIndex(ItemIndex)
  self.WidgetBP.CircleView_TrackList:BP_SetSelectedItem(ItemIndex)
  local SelectedItemWidget = self.WidgetBP.CircleView_TrackList:GetEntryWidgetFromItem(ItemIndex)
  if SelectedItemWidget then
    self:RefreshSelectedItem(nil, ItemIndex, SelectedItemWidget)
    return
  end
  if RetryCount < 5 then
    self.ViewModel:StartTimer_Callback(0.1, self, self.TryRefreshInitialSelectedItem, {
      CurTrackIndex,
      RetryCount + 1
    })
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:RefreshSelectedItem(delegateID, itemIndex, itemWidget)
  if self.bInitTrackList then
    return
  end
  local IndexN = itemIndex + 1
  if IndexN < 1 or IndexN > self.HorseRaceTrackUISys:GetTrackCount() then
    return
  end
  self.HorseRaceTrackUISys:ChangeCurTrackIdByIndexN(IndexN)
  itemWidget:PlayAnimation(itemWidget.Select_In)
  itemWidget.Image_Select_Frame:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  itemWidget.Overlay_Point_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  itemWidget.Overlay_Point_Unselected:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ColorHere2, ColorHere3, ColorHere4
  local IsUnlocked = self.HorseRaceTrackUISys:IsTrackUnlockedByIndexN(IndexN)
  local TrackID = self.HorseRaceTrackUISys:GetTrackIdByIndexN(IndexN)
  local IsUnlocking = self.HorseRaceTrackUISys:TryConsumeUnlockingByTrackID(TrackID)
  if IsUnlocked then
    itemWidget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    local SlateColorHere = UE.FSlateColor()
    SlateColorHere.SpecifiedColor = itemWidget.BestScoreTextColor[1]
    itemWidget.SPTextBlock_BestScore:SetColorAndOpacity(SlateColorHere)
    itemWidget.Overlay_Circle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Image_Icon_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Overlay_KeyTips_RenderOpacity", 1)
    ColorHere2 = self.WidgetBP.UMG_HorseRace_Step.TitleTextColor[1]
    ColorHere3 = self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[1]
    ColorHere4 = self.WidgetBP.UMG_HorseRace_Step.MaxProgressColor[1]
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 1)
    local Mat_ItemTrackImg = itemWidget.Image_RaceTrack:GetDynamicMaterial()
    if Mat_ItemTrackImg then
      Mat_ItemTrackImg:SetScalarParameterValue("Desaturation", 0)
    end
  else
    itemWidget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    if not IsUnlocking then
      itemWidget.Overlay_Circle:SetVisibility(UE.ESlateVisibility.Collapsed)
      itemWidget.Image_Icon_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 3)
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Overlay_KeyTips_RenderOpacity", 0.3)
      ColorHere2 = self.WidgetBP.UMG_HorseRace_Step.TitleTextColor[3]
      ColorHere3 = self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[3]
      ColorHere4 = self.WidgetBP.UMG_HorseRace_Step.MaxProgressColor[3]
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    else
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 0)
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Overlay_KeyTips_RenderOpacity", 1)
      ColorHere2 = self.WidgetBP.UMG_HorseRace_Step.TitleTextColor[1]
      ColorHere3 = self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[1]
      ColorHere4 = self.WidgetBP.UMG_HorseRace_Step.MaxProgressColor[1]
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 1)
    end
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_Title_ColorAndOpacity", ColorHere2)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", ColorHere3)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity", ColorHere4)
  if IsUnlocking then
    itemWidget.SPTextBlock_UnlockNewTips:SetText(self.ItemTrans_AnimUnlock)
    itemWidget.Overlay_Circle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.LockTips:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.UnlockNew:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Image_Icon_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Image_Icon_UnLock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget:PlayAnimation(itemWidget.Track_Unlock)
    local AnimEndTime = itemWidget.Track_Unlock:GetEndTime()
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimUnlockingEnd, {itemIndex})
  else
    itemWidget.Image_Icon_UnLock:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local PreTrackIndex, _ = self.HorseRaceTrackUISys:GetTrackIndexN()
  if PreTrackIndex then
    local PreitemWidget = self.WidgetBP.CircleView_TrackList:GetEntryWidgetFromItem(PreTrackIndex - 1)
    if PreitemWidget then
      PreitemWidget:PlayAnimation(itemWidget.Select_Out)
      PreitemWidget.Overlay_Circle:SetVisibility(UE.ESlateVisibility.Collapsed)
      local SlateColorHere = UE.FSlateColor()
      SlateColorHere.SpecifiedColor = itemWidget.BestScoreTextColor[2]
      PreitemWidget.SPTextBlock_BestScore:SetColorAndOpacity(SlateColorHere)
      PreitemWidget.Overlay_Point_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
      PreitemWidget.Overlay_Point_Unselected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local Mat_ItemTrackImg = PreitemWidget.Image_RaceTrack:GetDynamicMaterial()
      if Mat_ItemTrackImg then
        Mat_ItemTrackImg:SetScalarParameterValue("Desaturation", 1)
      end
    end
  end
  self:UpdateCurTrackImg()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:ShowCurBestScoreInfo(IsShow)
  if not IsShow then
    self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local _, CurTrackIndex = self.HorseRaceTrackUISys:GetTrackIndexN()
  local IconPath, ScoreText = self.HorseRaceTrackUISys:GetItemScoreLvIconAndScoreText(CurTrackIndex)
  local ScoreColor
  if not IconPath then
    local C_HorseRaceUI_MedalTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceUI_MedalTable, _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.NoRecord)
    if C_HorseRaceUI_MedalTableInfo then
      IconPath = C_HorseRaceUI_MedalTableInfo.BigMedalIconPath or C_HorseRaceUI_MedalTableInfo.SmallMedalIconPath
    end
    ScoreColor = self.WidgetBP.UMG_HorseRace_BestScore.ScoreColor[3]
  else
    local C_HorseRaceUI_MedalTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceUI_MedalTable, _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Gold)
    if C_HorseRaceUI_MedalTableInfo and IconPath == C_HorseRaceUI_MedalTableInfo.BigMedalIconPath then
      ScoreColor = self.WidgetBP.UMG_HorseRace_BestScore.ScoreColor[1]
    else
      ScoreColor = self.WidgetBP.UMG_HorseRace_BestScore.ScoreColor[2]
    end
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_SPTextBlock_BestScore_Text", ScoreText)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_SPTextBlock_BestScore_ColorAndOpacity", ScoreColor)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Image_GLine_ColorAndOpacity", ScoreColor)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Image_GLight_ColorAndOpacity", ScoreColor)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Image_Medal_Visibility", UE.ESlateVisibility.Collapsed)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadedInfoBestScoreIcon)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_HorseRace_BestScore:PlayAnimation(self.WidgetBP.UMG_HorseRace_BestScore.Common_In)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:AnimUnlockingEnd(itemIndex)
  local ItemWidget = self.WidgetBP.CircleView_TrackList:GetEntryWidgetFromItem(itemIndex)
  local IsSelectedItem = self.WidgetBP.CircleView_TrackList:GetAttachedEleIndex() == itemIndex
  if ItemWidget then
    if IsSelectedItem then
      local SlateColorHere = UE.FSlateColor()
      SlateColorHere.SpecifiedColor = ItemWidget.BestScoreTextColor[1]
      ItemWidget.SPTextBlock_BestScore:SetColorAndOpacity(SlateColorHere)
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 0)
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Overlay_KeyTips_RenderOpacity", 1)
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[1])
      self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.MaxProgressColor[1])
      local Mat_ItemTrackImg = ItemWidget.Image_RaceTrack:GetDynamicMaterial()
      if Mat_ItemTrackImg then
        Mat_ItemTrackImg:SetScalarParameterValue("Desaturation", 0)
      end
    end
    ItemWidget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    ItemWidget.Image_Icon_UnLock:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  self.HorseRaceTrackUISys:TryExitSystem()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnClicked()
  local IsTrackUnlockState = self.HorseRaceTrackUISys:IsTrackUnlockState()
  if not IsTrackUnlockState then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1830900011)
      return
    end
    return
  end
  self:SwitchToConfirmUI()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnPressed()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnReleased()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press, 0, 1, 1)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnHovered()
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Border_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnUnhovered()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover, 0, 1, 1)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnShowCurrencyWidget()
  self.UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.UMG_Common_CurrencyList.WidgetBP, self.UMG_Common_CurrencyList.ControllerID)
  self.popup:GetViewModel():OpenWidgetByID(self.UMG_Common_CurrencyList.ControllerID)
  self.UMG_Common_CurrencyList:OnShowRuleBtn("HorseRace")
  self.UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("c_UMG_HorseRaceUI_SelectRaceTrack_Main")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:UpdateCurTrackImg()
  local TrackMapPath, TrackBgMapPath = self.HorseRaceTrackUISys:GetCurTrackMapImg()
  if TrackBgMapPath then
    self.IsLoadingTrackBgMapImg = true
    self.ViewModel:StartTimer_Callback(self.WidgetBP.OpenLoadMapTips_Time, self, self.JudgeShowLoadingUI)
    self.IconLoader:LoadIcon(TrackBgMapPath, self, self.OnLoadedTrackBgMapImg)
  end
  if TrackMapPath then
    self.IconLoader:LoadIcon(TrackMapPath, self, self.OnLoadedTrackMapImg)
  end
  self:InitTrackImgLocation()
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:JudgeShowLoadingUI()
  if self.IsLoadingTrackBgMapImg then
    self:SetWidgetLuaBindingValue("UMG_Common_Light_Load_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Map_Overlay_Visibility", UE.ESlateVisibility.Collapsed)
    self.IsLoadingTrackBgMapImg = false
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnLoadedTrackMapImg(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("Image_RaceTrack_SetBrushFromTexture", TextureAsset)
  local RaceTrackBrush = self.WidgetBP.Image_RaceTrack.Brush
  local RaceTrackVXBrush = self.WidgetBP.Image_RaceTrack_VX.Brush
  RaceTrackVXBrush.ImageSize.X = RaceTrackBrush.ImageSize.X
  RaceTrackVXBrush.ImageSize.Y = RaceTrackBrush.ImageSize.Y
  self.WidgetBP.Image_RaceTrack_VX:SetBrush(RaceTrackVXBrush)
  local IsUnlocked = self.HorseRaceTrackUISys:IsTrackUnlockState()
  if IsUnlocked then
    local Mat_RaceTrack_VX = self.WidgetBP.Image_RaceTrack_VX:GetDynamicMaterial()
    if Mat_RaceTrack_VX then
      Mat_RaceTrack_VX:SetTextureParameterValue("BaseColorTexture", TextureAsset)
    end
    self:SetWidgetLuaBindingValue("Image_RaceTrack_VX_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Image_RaceTrack_VX_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnLoadedTrackBgMapImg(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("Image_BigMap_SetBrushFromTexture", TextureAsset)
  self:SetWidgetLuaBindingValue("UMG_Common_Light_Load_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Map_Overlay_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IsLoadingTrackBgMapImg = false
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnLoadedItemBg(TextureAsset, Index)
  if not TextureAsset then
    return
  end
  local itemWidget = self.WidgetBP.CircleView_TrackList:GetEntryWidgetFromItem(Index)
  if itemWidget then
    local Mat_ItemTrackImg = itemWidget.Image_RaceTrack:GetDynamicMaterial()
    if Mat_ItemTrackImg then
      Mat_ItemTrackImg:SetTextureParameterValue("BaseTexture", TextureAsset)
    end
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnLoadedItemScoreIcon(TextureAsset, Index)
  if not TextureAsset then
    return
  end
  local Widget = self.WidgetBP.CircleView_TrackList:GetEntryWidgetFromItem(Index)
  if Widget then
    Widget.Image_Medal:SetBrushFromTexture(TextureAsset)
    Widget.Image_Medal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnLoadedInfoBestScoreIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Image_Medal_SetBrushFromTexture", TextureAsset)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_BestScore_Image_Medal_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main:OnInputDeviceChanged(DeviceType)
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

return c_UMG_HorseRaceUI_SelectRaceTrack_Main
