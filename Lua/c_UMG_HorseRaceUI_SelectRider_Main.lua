local c_UMG_HorseRaceUI_SelectRider_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRaceUI_SelectRider_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Overlay_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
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
    UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Progress_3_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Progress_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_RaceTrack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_RaceTrack_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPTextBlock_RaceTrackName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Medal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Medal_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPTextBlock_BestScoreTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_Title_Title_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Filter_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SwitchShowHide_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_UMG_Common_Close_Btn_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Focus_ShowHide_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_HandleKey_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.bindId0 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabList.BP_OnEntryInitialized, self, self.RefreshPageList)
  self.bindId0_1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabList.BP_OnEntryReleased, self, self.RefreshPageListReleased)
  self.HorseRaceRiderUISys = self:GetSubModuleSystem("HorseRaceRiderUISys")
  self.HorseRaceTrackUISys = self:GetSubModuleSystem("HorseRaceTrackUISys")
  self:InitializeIconLoader()
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.bindPageListItemState = {
    {},
    {},
    {}
  }
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId0)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId0_1)
  self:UnInitializeIconLoader()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  for _, bindIdTab in pairs(self.bindPageListItemState) do
    for _, bindId in pairs(bindIdTab) do
      _SP.DelegateEntry:UnRegisterCppDelegate(bindId)
    end
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnShow()
  self:SetWidgetLuaBindingValue("UMG_Common_Filter_Group_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_Close_Btn_WidgetSwitcher_Btn_ActiveWidgetIndex", 1)
  self.IsHideUIState = false
  self.WidgetBP:PlayAnimation(self.WidgetBP.ShowUI)
  self.CharacterItemLvStr = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_Title_Title_Name_Text", 1830900001)
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRace_Step_SPTextBlock_Title_Text", 1830900013)
  self:InitTrackInfo()
  self:InitBtnInfo()
  self:RefreshPageListCount()
end

function c_UMG_HorseRaceUI_SelectRider_Main:InitTrackInfo()
  local C_Info = self.HorseRaceTrackUISys:GetCliTrackInfoByCurID()
  if C_Info then
    if C_Info.TrackName then
      self:SetWidgetLuaBindingLocalizedText("SPTextBlock_RaceTrackName_Text", C_Info.TrackName)
    else
      self:SetWidgetLuaBindingValue("TextBlock_RaceName_Text", "")
    end
    self:SetWidgetLuaBindingValue("Image_RaceTrack_Visibility", UE.ESlateVisibility.Collapsed)
    if C_Info.TrackReadyMap then
      self.IconLoader:LoadIcon(C_Info.TrackReadyMap, self, self.OnLoadedTrackIcon)
    end
  end
  local _, CurTrackIndex = self.HorseRaceTrackUISys:GetTrackIndexN()
  self:SetWidgetLuaBindingValue("Image_Medal_Visibility", UE.ESlateVisibility.Collapsed)
  if self.HorseRaceTrackUISys:GetIsTaskTrack() then
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_BestScoreTips_Text", 1830900033)
    local RankText = self.HorseRaceTrackUISys:GetTaskModeBestRankText()
    self:SetWidgetLuaBindingValue("SPTextBlock_BestScore_Text", RankText)
  else
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_BestScoreTips_Text", 1830900005)
    local IconPath, ScoreText = self.HorseRaceTrackUISys:GetItemScoreLvIconAndScoreText(CurTrackIndex, false)
    self:SetWidgetLuaBindingValue("SPTextBlock_BestScore_Text", ScoreText)
    if IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadedScoreLvIcon)
    end
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:InitBtnInfo()
  if self.HorseRaceTrackUISys:GetIsTaskTrack() then
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_Text", "2")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text", "/2")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_Text", "3")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text", "/3")
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local CharacterId = self.HorseRaceRiderUISys:GetCurRiderCharacterId()
  if self.HorseRaceRiderUISys:IsBannedCharacter(CharacterId) then
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[3])
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[2])
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Border_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Arrow_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.ArrowColor[2])
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_Title_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.TitleTextColor[2])
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.MaxProgressColor[2])
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnHidden()
end

function c_UMG_HorseRaceUI_SelectRider_Main:RefreshPageListCount()
  self.HorseRaceRiderUISys:SetCurListTypeIndex(0)
  self:RefreshCharacterListCount()
  local StaticNum = 2
  self.WidgetBP.UniFallView_TabList:BP_SetListItems(StaticNum)
end

function c_UMG_HorseRaceUI_SelectRider_Main:RefreshPageList(delegateID, itemIndex, itemWidget, IsChangeIcon)
  local IconPath, BgPath
  if 0 == itemIndex then
    local CharacterId = self.HorseRaceRiderUISys:GetCurRiderCharacterId()
    itemWidget.Overlay_Empty:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Overlay_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Overlay_Changeable:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    IconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(CharacterId)
    local P_CharacterTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterId)
    if P_CharacterTable.Rare_Type == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      BgPath = "/Game/UI/Common/Atlas/Icon/HorseRace/TabBg/T_HorseRace_TabBg_05.T_HorseRace_TabBg_05"
    elseif P_CharacterTable.Rare_Type == _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
      BgPath = "/Game/UI/Common/Atlas/Icon/HorseRace/TabBg/T_HorseRace_TabBg_04.T_HorseRace_TabBg_04"
    else
      BgPath = "/Game/UI/Common/Atlas/Icon/HorseRace/TabBg/T_HorseRace_TabBg_03.T_HorseRace_TabBg_03"
    end
  elseif 1 == itemIndex then
    IconPath = "/Game/UI/Common/Atlas/Icon/HorseRace/HorseIcon/T_HorseRace_HorseIcon_01.T_HorseRace_HorseIcon_01"
    itemWidget.Overlay_Empty:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Overlay_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Overlay_Changeable:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif 2 == itemIndex then
    itemWidget.Overlay_Empty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Overlay_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Overlay_Changeable:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    return
  end
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadedPageItemIcon, itemIndex, "Image_Avatar")
  end
  if BgPath then
    self.IconLoader:LoadIcon(BgPath, self, self.OnLoadedPageItemIcon, itemIndex, "Image_Bg_Quality")
  end
  if IsChangeIcon then
    return
  end
  if itemIndex == self.HorseRaceRiderUISys:GetCurListTypeIndex() then
    itemWidget.Panel_Select_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Image_Selected_Border:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Image_Normal_Decorate:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget:PlayAnimation(itemWidget.Change_Loop, 0, 0)
  else
    itemWidget.Panel_Select_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Image_Selected_Border:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Image_Normal_Decorate:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget:StopAnimation(itemWidget.Change_Loop)
  end
  self.bindPageListItemState[1][itemIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_Click.OnClicked, self, self.OnClickPageItems, itemIndex)
  self.bindPageListItemState[2][itemIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_Click.OnPressed, self, self.OnPressPageItems, itemIndex)
  self.bindPageListItemState[3][itemIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_Click.OnReleased, self, self.OnUnPressPageItems, itemIndex)
end

function c_UMG_HorseRaceUI_SelectRider_Main:RefreshPageListReleased(delegateID, itemIndex, itemWidget)
  local itemIndexN = itemIndex + 1
  for _, tab in pairs(self.bindPageListItemState) do
    local bindId = tab[itemIndexN]
    if bindId then
      _SP.DelegateEntry:UnRegisterCppDelegate(bindId)
      tab[itemIndexN] = nil
    end
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnClickPageItems(delegateID, ListTypeIndex)
  local CurListTypeIndex = self.HorseRaceRiderUISys:GetCurListTypeIndex()
  if 0 ~= ListTypeIndex then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1830900030)
      return
    end
    return
  else
    local CurPageItemWidget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(CurListTypeIndex)
    CurPageItemWidget:PlayAnimation(CurPageItemWidget.Select_In)
    return
  end
  if ListTypeIndex == CurListTypeIndex then
    return
  end
  local CurPageItemWidget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(CurListTypeIndex)
  if CurPageItemWidget then
    CurPageItemWidget:PlayAnimation(CurPageItemWidget.Select_Out)
  end
  local NextPageItemWidget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(ListTypeIndex)
  if NextPageItemWidget then
    NextPageItemWidget.Panel_Select_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    NextPageItemWidget.Image_Selected_Border:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    NextPageItemWidget.Image_Normal_Decorate:SetVisibility(UE.ESlateVisibility.Collapsed)
    NextPageItemWidget:PlayAnimation(CurPageItemWidget.Select_In)
  end
  self.HorseRaceRiderUISys:SetCurListTypeIndex(ListTypeIndex)
  self:RefreshCharacterListCount()
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnPressPageItems(delegateID, CurListTypeIndex)
  local CurPageItemWidget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(CurListTypeIndex)
  if CurPageItemWidget then
    CurPageItemWidget:PlayAnimation(CurPageItemWidget.Press)
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnUnPressPageItems(delegateID, CurListTypeIndex)
  local CurPageItemWidget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(CurListTypeIndex)
  if CurPageItemWidget then
    CurPageItemWidget:PlayAnimationReverse(CurPageItemWidget.Press)
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:RefreshCharacterListCount()
  local CharactersCount = self.HorseRaceRiderUISys:GetCharactersCount()
  self.WidgetBP.List_CharacterList:BP_SetListItems(CharactersCount)
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_List_CharacterList_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  EntryController:InitView()
  local CharacterInfo = self.HorseRaceRiderUISys:GetCharacterInfoByIndexN(LuaIndex)
  if CharacterInfo then
    local CurRiderCharacterIndex = self.HorseRaceRiderUISys:GetCurRiderCharacterIndex()
    EntryController:SetSelect(CurRiderCharacterIndex == LuaIndex)
    EntryController:SetIconPath(_SP.UIManager.UIIconManager:GetCharacterCardIcon(CharacterInfo.character_id))
    EntryController:SetBgPath(_SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, CharacterInfo.rare_type))
    EntryController:SetItemCountText(self.CharacterItemLvStr .. tostring(CharacterInfo.level))
    EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClick_CharacterItem, 0, LuaIndex)
    local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterInfo.element_type)
    EntryController:SetTag_Slot_CornerGroup("CharacterIdentity", ElementInfo and ElementInfo.ElementIconColor)
    local IsLimit = self.HorseRaceRiderUISys:IsBannedCharacter(CharacterInfo.character_id)
    EntryController:SetTag_Slot_State(IsLimit and "Ban" or "None")
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnClick_CharacterItem(delegateID, itemIndexN)
  local CurRiderCharacterIndex = self.HorseRaceRiderUISys:GetCurRiderCharacterIndex()
  if CurRiderCharacterIndex == itemIndexN then
    return
  end
  local PreWidget = self.WidgetBP.List_CharacterList:GetEntryWidgetFromItem(CurRiderCharacterIndex - 1)
  if PreWidget then
    PreWidget:WBPSetSelect(false)
  end
  local Widget = self.WidgetBP.List_CharacterList:GetEntryWidgetFromItem(itemIndexN - 1)
  if Widget then
    Widget:WBPSetSelect(true)
  end
  self.HorseRaceRiderUISys:ChangeDisplayCharacter(itemIndexN)
  local PageListWidget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(0)
  self:RefreshPageList(nil, 0, PageListWidget, true)
  PageListWidget:PlayAnimation(PageListWidget.Refresh)
  local CharacterId = self.HorseRaceRiderUISys:GetCurRiderCharacterId()
  if self.HorseRaceRiderUISys:IsBannedCharacter(CharacterId) then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1000012209)
    end
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[3])
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_2_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Progress_3_WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity", self.WidgetBP.UMG_HorseRace_Step.NowProgressColor[2])
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Back_btn_OnClicked()
  self.HorseRaceRiderUISys:TryExitSystem()
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnClicked()
  local CharacterId = self.HorseRaceRiderUISys:GetCurRiderCharacterId()
  if self.HorseRaceRiderUISys:IsBannedCharacter(CharacterId) then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1000012209)
    end
  else
    self.HorseRaceRiderUISys:RequestJoinHorseTrack()
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnPressed()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press)
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnReleased()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Press, 0, 1, 1)
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnHovered()
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Border_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover)
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_UMG_HorseRace_Step_Button_Click_OnUnhovered()
  self.WidgetBP.UMG_HorseRace_Step:PlayAnimation(self.WidgetBP.UMG_HorseRace_Step.Hover, 0, 1, 1)
end

function c_UMG_HorseRaceUI_SelectRider_Main:BindEvent_Button_SwitchShowHide_ButtonClickedEvent()
  self.IsHideUIState = not self.IsHideUIState
  local HideUIBtnIconPath = ""
  local HorseRaceSystem = self:GetOtherSubModule("HorseRace")
  if self.IsHideUIState then
    self.WidgetBP:PlayAnimation(self.WidgetBP.HideUI)
    HideUIBtnIconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/M/T_Common_Icon_M_Show.T_Common_Icon_M_Show"
    HorseRaceSystem:ChangeDisplayTypeToObserve()
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  else
    self.WidgetBP:PlayAnimation(self.WidgetBP.ShowUI)
    HideUIBtnIconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/M/T_Common_Icon_M_Hide.T_Common_Icon_M_Hide"
    HorseRaceSystem:ChangeDisplayTypeToMain()
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
  end
  self.IconLoader:LoadIcon(HideUIBtnIconPath, self, self.OnHideUIBtnLoadIcon)
end

function c_UMG_HorseRaceUI_SelectRider_Main:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("c_UMG_HorseRaceUI_SelectRaceTrack_Main")
  self.LoadHeadIcon = {}
end

function c_UMG_HorseRaceUI_SelectRider_Main:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnLoadedScoreLvIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("Image_Medal_SetBrushFromTexture", TextureAsset)
  self:SetWidgetLuaBindingValue("Image_Medal_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnLoadedTrackIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("Image_RaceTrack_SetBrushFromTexture", TextureAsset)
  self:SetWidgetLuaBindingValue("Image_RaceTrack_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnLoadedPageItemIcon(TextureAsset, itemIndex, IconName)
  if not TextureAsset then
    return
  end
  local Widget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(itemIndex)
  if Widget then
    Widget[IconName]:SetBrushFromTexture(TextureAsset)
  end
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnHideUIBtnLoadIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("Button_SwitchShowHide_Img_Icon_SetBrushFromTexture", TextureAsset)
end

function c_UMG_HorseRaceUI_SelectRider_Main:OnInputDeviceChanged(DeviceType)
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

return c_UMG_HorseRaceUI_SelectRider_Main
