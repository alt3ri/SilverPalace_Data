local c_UMG_ObtainRareItem_Popup_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ItemBgType = _SP.DataManager.DataEnumTypeConfig.ItemBgType

function c_UMG_ObtainRareItem_Popup_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Character_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Character_While_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_NameBoard_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_NameBoard_L_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_L_Txt_Type_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_L_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_L_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_L_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_L_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_S_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_S_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_S_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_LoadingBlack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Character_While_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Icon_Motive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Weapon_Card_Star_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Weapon_Card_Star_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Weapon_Card_Star_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Weapon_Card_Star_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Weapon_Card_Star_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Weapon_Card_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VFX_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vehicle_Name_Text_Vehicle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScaleBox_Vehice_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vehicle_Name_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Vehicle_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Vehicle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HandleKey_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ObtainRareItemsPopupModule = self.ParentSubModule
  self.RareItemsSystem = self.ObtainRareItemsPopupModule:GetRareItemsSystem()
  self.SequencePlayer = self.ObtainRareItemsPopupModule:GetSequencePlayer()
  self.BindID_MovieLoadFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.BindID_MovieStartPlay = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieStartPlay, self, self.OnMovieStartPlay)
  self.BindID_MoviePlayOver = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMoviePlayOver, self, self.OnMoviePlayOver)
  self.BindID_SequenceEnded = self.SequencePlayer:RegisterOnSequenceEnded(self, self.OnSequenceEnded)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.ListStarHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Common_NameBoard_L.List_Level.BP_OnEntryInitialized, self, self._OnListStarEntryInitialized)
  self.ListStarReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_NameBoard_L.List_Level.BP_OnEntryReleased, self, self._OnListStarEntryReleased)
  self.ListStarMotiveHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Common_NameBoard_S.List_Level.BP_OnEntryInitialized, self, self._OnListStarMotiveEntryInitialized)
  self.ListStarMotiveReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_NameBoard_S.List_Level.BP_OnEntryReleased, self, self._OnListStarMotiveEntryReleased)
  self.EntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Item.BP_OnEntryInitialized, self, self._OnItemEntryInitialized)
  self.EntryInitReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Item.BP_OnEntryReleased, self, self._OnItemEntryReleased)
  self.WidgetBinding.Panel_Character_Visibility = UE.ESlateVisibility.Collapsed
  self.ItemClickHandle = {}
  self.ItemList = {}
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.bAudioMixOn = false
  self.bAcquireBgmPlayed = false
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:OnInitialize RedDotUIModule is nil")
  end
  self.PopupRedDotRegID = nil
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Continue_Text", 1000001002)
end

function c_UMG_ObtainRareItem_Popup_New:OnUnInitialize()
  self:_ApplyWorldRenderingOnClose("OnUnInitialize")
  if self.BindID_MovieLoadFinish then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_MovieLoadFinish)
    self.BindID_MovieLoadFinish = nil
  end
  if self.BindID_MovieStartPlay then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_MovieStartPlay)
    self.BindID_MovieStartPlay = nil
  end
  if self.BindID_MoviePlayOver then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_MoviePlayOver)
    self.BindID_MoviePlayOver = nil
  end
  if self.BindID_SequenceEnded then
    self.SequencePlayer:UnRegisterOnSequenceEnded(self.BindID_SequenceEnded)
    self.BindID_SequenceEnded = nil
  end
  if self.ListStarHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListStarHandle)
    self.ListStarHandle = nil
  end
  if self.ListStarReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListStarReleasedHandle)
    self.ListStarReleasedHandle = nil
  end
  if self.ListStarMotiveHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListStarMotiveHandle)
    self.ListStarMotiveHandle = nil
  end
  if self.ListStarMotiveReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListStarMotiveReleasedHandle)
    self.ListStarMotiveReleasedHandle = nil
  end
  if self.EntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitHandle)
    self.EntryInitHandle = nil
  end
  if self.EntryInitReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitReleasedHandle)
    self.EntryInitReleasedHandle = nil
  end
  self.ObtainRareItemsPopupModule = nil
  self.RareItemsSystem = nil
  self.SequencePlayer = nil
  self.ItemClickHandle = nil
  self.ItemTable = nil
  self.ItemUITable = nil
  _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnUnInitialize self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_ObtainRareItem_Popup_New")
    self.BDisableInput = false
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnShow()
  self.Star_In_Playing = false
  self.Star_Out_Playing = false
  self.UI_In_Playing = false
  self.bMoviePlaying = false
  self.bSequencePlaying = false
  self.bAudioMixOn = false
  self.bAcquireBgmPlayed = false
  self.DisplayItemLength = self.RareItemsSystem:GetDisplayItemLength()
  self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
  self.PreciousAwardData = self.RareItemsSystem:GetPreciousAwardData()
  self.bWorldRenderingCloseHandled = false
  if _SP.OwningGameInstance ~= nil then
    _SP.OwningGameInstance:DisableWorldRendering()
    _SP.Logger.LogWithGFrameNumber("[ObtainRareItems][WorldRendering] Action=Disable Reason=OnShow Source=%s Widget=%s", tostring(self.PreciousAwardData and self.PreciousAwardData.Source), tostring(self.WidgetName))
  end
  self.CharacterID = self.PreciousAwardData.CharacterID
  self.MotiveID = self.PreciousAwardData.MotiveID
  self.VehicleID = self.PreciousAwardData.VehicleID
  self.SkinID = self.PreciousAwardData.SkinID
  self.AcquireMoviePath = nil
  self.AcquireSequenceID = nil
  self.WidgetBP.List_Item:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_Character_Visibility = UE.ESlateVisibility.Collapsed
  self.bPlayAcquirePerform, self.bCanSkipAcquirePerform = self.ParentSubModule:GetObtainRareItemPerformPolicy(self.PreciousAwardData)
  _SP.Logger.LogFormat("[ObtainRareItems] c_UMG_ObtainRareItem_Popup_New:OnShow ItemID:%s Rare:%s bPlayAcquirePerform:%s bCanSkipAcquirePerform:%s", tostring(self.PreciousAwardData.ItemID), tostring(self.PreciousAwardData.Rare), tostring(self.bPlayAcquirePerform), tostring(self.bCanSkipAcquirePerform))
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  self:RefreshUIContent()
  self:_PlayAcquireBgm()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ObtainRareItem_Popup_New:_ApplyWorldRenderingOnClose(Reason)
  if self.bWorldRenderingCloseHandled ~= false or _SP.OwningGameInstance == nil then
    return
  end
  local Source = self.PreciousAwardData and self.PreciousAwardData.Source
  if Source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD then
    _SP.OwningGameInstance:DisableWorldRendering()
  else
    _SP.OwningGameInstance:EnableWorldRendering()
  end
  self.bWorldRenderingCloseHandled = true
  _SP.Logger.LogWithGFrameNumber("[ObtainRareItems][WorldRendering] Action=%s Reason=%s Source=%s Widget=%s", Source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD and "Disable" or "Enable", Reason, tostring(Source), tostring(self.WidgetName))
end

function c_UMG_ObtainRareItem_Popup_New:OnHidden()
  self:_ApplyWorldRenderingOnClose("OnHidden")
  if self.RedDotUIModule then
    if self.PopupRedDotRegID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PopupRedDotRegID)
      self.PopupRedDotRegID = nil
    end
    self.RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem)
  end
  if self.bMoviePlaying then
    self.bMoviePlaying = false
    self.WidgetBP.MoviePlayerPanel_BG:Close()
    self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
  end
  if self.bSequencePlaying then
    self.bSequencePlaying = false
    self.SequencePlayer:TryStopSequence()
  end
  self:_PlayAudioMixOff()
  self:_StopBgm()
  self:_PlayAudioCloseStop()
  self.bAudioMixOn = false
  self.bAcquireBgmPlayed = false
  self.AcquireMoviePath = nil
  self.WidgetBP:StopAllAnimations()
  self.Star_In_Playing = false
  self.Star_Out_Playing = false
  self.UI_In_Playing = false
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnHidden self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_ObtainRareItem_Popup_New")
    self.BDisableInput = false
  end
end

function c_UMG_ObtainRareItem_Popup_New:_OnItemEntryInitialized(DelegateID, ItemIndex, Widget)
  local Index = ItemIndex + 1
  if not Widget then
    return
  end
  if self.ItemClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[Index])
    self.ItemClickHandle[Index] = nil
  end
  self.ItemClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Item.Btn_ClickArea.OnClicked, self, function()
    self:_OnRewardItemClicked(Index)
  end)
  local ItemIconPath = ""
  local RareIconPath = ""
  local ItemData = self.ItemList[Index]
  if not ItemData then
    return
  end
  local ID = ItemData.ItemID
  local Num = ItemData.ItemNum
  local Rare = ItemData.Rare
  local IsExtraAwardList = ItemData.IsExtraAwardList
  RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(ItemBgType.Small_2K, Rare)
  if self.ItemUITable then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local ItemUIInfo = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(ID) or self.ItemUITable[ID]
    if ItemUIInfo then
      ItemIconPath = ItemUIInfo.Icon or ""
    end
  end
  local ItemUI = Widget.Item
  if not ItemUI then
    return
  end
  _SP.UIManager:SetNavigationContextId(ItemUI, 1, false)
  if "" ~= ItemIconPath then
    self:LoadIcon(ItemIconPath, self, self._OnLoadIcon, ItemUI.ItemContent.Img_Item)
  end
  if "" ~= RareIconPath then
    self:LoadIcon(RareIconPath, self, self._OnLoadIcon, ItemUI.ItemContent.Img_Bg_Quality)
  end
  ItemUI.ItemContent.Txt_Num:SetText(Num)
  if IsExtraAwardList then
    Widget.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ExtraAward_View))
  else
    Widget.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ConvertAward_View))
  end
end

function c_UMG_ObtainRareItem_Popup_New:_OnItemEntryReleased(DelegateID)
  local num = self.WidgetBP.List_Item:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.List_Item:GetEntryWidgetFromItem(i - 1)
    if not widget and self.ItemClickHandle[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickHandle[i])
      self.ItemClickHandle[i] = nil
    end
  end
end

function c_UMG_ObtainRareItem_Popup_New:_OnRewardItemClicked(DataIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:_OnRewardItemClicked : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:_OnRewardItemClicked : PopupSystem is nil")
    return
  end
  local ItemData = self.ItemList[DataIndex]
  if not ItemData then
    return
  end
  local ItemListIds = {}
  local ItemNumList = {}
  for i = 1, #self.ItemList do
    table.insert(ItemListIds, self.ItemList[i].ItemID)
    table.insert(ItemNumList, self.ItemList[i].ItemNum)
  end
  local isShowJumpLocked = false
  if self.PreciousAwardData and self.PreciousAwardData.Source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD then
    isShowJumpLocked = true
  end
  local args = {
    ItemListIds = ItemListIds,
    CurClickIndex = DataIndex,
    ItemNumList = ItemNumList,
    isShowJumpLocked = isShowJumpLocked
  }
  PopupSystem:OnShowPropsTips(args)
  self.RareItemsSystem:HideSpecialTopSkipUI()
end

function c_UMG_ObtainRareItem_Popup_New:_OnListStarEntryInitialized(DelegateID, ItemIndex, Widget)
end

function c_UMG_ObtainRareItem_Popup_New:_OnListStarEntryReleased(DelegateID)
end

function c_UMG_ObtainRareItem_Popup_New:_OnListStarMotiveEntryInitialized(DelegateID, ItemIndex, Widget)
end

function c_UMG_ObtainRareItem_Popup_New:_OnListStarMotiveEntryReleased(DelegateID)
end

function c_UMG_ObtainRareItem_Popup_New:_OnLoadIcon(Image, widget)
  if Image and widget then
    widget:SetBrushFromTexture(Image, true)
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ObtainRareItem_Popup_New:_OnLoadIconAndTexture(Image, widget, VMVisibilityName)
  if Image and widget then
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding[VMVisibilityName] = UE.ESlateVisibility.SelfHitTestInvisible
    local ImageMaterial = widget:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnPlayStarInAnimation()
  local Args = {
    WidgetBP = self.WidgetBP,
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnStarInAnimationEnd,
    AnimationName = "Star_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self.Star_In_Playing = true
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_ObtainRareItem_Popup_New:OnStarInAnimationEnd()
  if self.Star_In_Playing then
    self.Star_In_Playing = false
    self:OnPlayStartOutAnimation()
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnPlayStartOutAnimation()
  local Args = {
    WidgetBP = self.WidgetBP,
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnStarOutAnimationEnd,
    AnimationName = "Star_Out",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self.Star_Out_Playing = true
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_ObtainRareItem_Popup_New:OnStarOutAnimationEnd()
  if self.Star_Out_Playing then
    self.Star_Out_Playing = false
    if self.AcquireMoviePath then
      if not _SP.SPUtil.IsNullOrEmpty(self.AcquireMoviePath) then
        _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnStarOutAnimationEnd self.AcquireMoviePath:%s", self.AcquireMoviePath)
        self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(self.AcquireMoviePath, false)
        self.bMoviePlaying = true
        self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
        if self.bMoviePlaying and self.bCanSkipAcquirePerform then
          self.RareItemsSystem:ShowSpecialTopSkipUI()
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
        else
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
        end
      else
        local ItemID = self.PreciousAwardData and self.PreciousAwardData.ItemID or 0
        _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:OnStarOutAnimationEnd MovieFullPath is nil! self.AcquireMoviePath:%s, ItemID:%d", self.AcquireMoviePath, ItemID)
        self:OnMovieOrSequenceEnded()
      end
    elseif self.AcquireSequenceID and self.CharacterID and self.CharacterID > 0 then
      if _SP.OwningGameInstance ~= nil then
        _SP.OwningGameInstance:EnableWorldRendering()
        _SP.Logger.LogWithGFrameNumber("[ObtainRareItems][WorldRendering] Action=Enable Reason=SequenceStart Source=%s Widget=%s", tostring(self.PreciousAwardData.Source), tostring(self.WidgetName))
      end
      self.bSequencePlaying = self.SequencePlayer:TryPlaySequence(self.CharacterID)
      if self.bSequencePlaying then
        self:_PlayAudioMixOn()
        self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
        if self.bCanSkipAcquirePerform then
          self.RareItemsSystem:ShowSpecialTopSkipUI()
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
        else
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
        end
      else
        self:OnMovieOrSequenceEnded()
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnStarOutAnimationEnd PlaySequence Failed! self.CharacterID:%s", self.CharacterID)
      end
    else
      self:OnMovieOrSequenceEnded()
    end
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnPlayVideo()
  if self.AcquireMoviePath then
    if not _SP.SPUtil.IsNullOrEmpty(self.AcquireMoviePath) then
      _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnPlayVideo self.AcquireMoviePath:%s", self.AcquireMoviePath)
      self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(self.AcquireMoviePath, false)
      self.bMoviePlaying = true
      self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
    else
      _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:OnPlayVideo MovieFullPath is nil! self.AcquireMoviePath:%s", self.AcquireMoviePath)
      self:OnMovieOrSequenceEnded()
    end
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:OnPlayVideo self.AcquireMoviePath is nil!")
    self:OnMovieOrSequenceEnded()
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnMovieOrSequenceEnded()
  if self.bIsShow and _SP.OwningGameInstance ~= nil then
    _SP.OwningGameInstance:DisableWorldRendering()
    _SP.Logger.LogWithGFrameNumber("[ObtainRareItems][WorldRendering] Action=Disable Reason=PerformEnd Source=%s Widget=%s", tostring(self.PreciousAwardData and self.PreciousAwardData.Source), tostring(self.WidgetName))
  end
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnMovieOrSequenceEnded")
  self:_PlayAudioMixOff()
  self:_StopBgm()
  self.bSequencePlaying = false
  if self.bMoviePlaying then
    self.WidgetBP.MoviePlayerPanel_BG:Close()
    self.bMoviePlaying = false
  end
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Collapsed
  self.RareItemsSystem:HideSpecialTopSkipUI()
  self:OnShowUIContent()
end

function c_UMG_ObtainRareItem_Popup_New:OnShowUIContent()
  self.WidgetBinding.Panel_Character_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBP.List_Item:SetVisibility(UE.ESlateVisibility.Visible)
  local AnimationName = "Blue_In"
  if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R then
    AnimationName = "Blue_In"
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SR then
    AnimationName = "Purple_In"
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    AnimationName = "Gold_In"
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:OnShowUIContent self.PreciousAwardData.Rare not valid! self.PreciousAwardData.Rare: %s", self.PreciousAwardData.Rare)
  end
  local Args = {
    WidgetBP = self.WidgetBP,
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnContentAnimationEnd,
    AnimationName = AnimationName,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self.UI_In_Playing = true
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  self:_PlayAudioMixOff()
  self.BDisableInput = true
  _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnShowUIContent self.BDisableInput %s", tostring(self.BDisableInput))
  _SP.UIManager:DisableInput("c_UMG_ObtainRareItem_Popup_New")
end

function c_UMG_ObtainRareItem_Popup_New:OnContentAnimationEnd()
  if self.UI_In_Playing then
    self.UI_In_Playing = false
  end
  _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnContentAnimationEnd self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_ObtainRareItem_Popup_New")
    self.BDisableInput = false
    if self.DisplayItemLength > 1 then
      self.RareItemsSystem:ShowSpecialTopSkipUI()
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
    else
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
    end
  end
end

function c_UMG_ObtainRareItem_Popup_New:_GetC_CharacterClientTableRow(CharacterID)
  local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
  return C_CharacterClientTableRow or nil
end

function c_UMG_ObtainRareItem_Popup_New:_GetP_CharacterTableRow(CharacterID)
  local P_CharacterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
  return P_CharacterTableRow or nil
end

function c_UMG_ObtainRareItem_Popup_New:_GetC_IdentityTableRow(Indetity_Type)
  local C_IdentityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, Indetity_Type)
  return C_IdentityTableRow or nil
end

function c_UMG_ObtainRareItem_Popup_New:_GetP_MotiveTableRow(MotiveID)
  local P_MotiveTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, MotiveID)
  return P_MotiveTableRow or nil
end

function c_UMG_ObtainRareItem_Popup_New:_GetC_MotiveTableRow(MotiveID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local C_MotiveTableRow = nil ~= ItemTableReader and ItemTableReader:GetMotiveUIConfig(MotiveID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveTable, MotiveID)
  return C_MotiveTableRow or nil
end

function c_UMG_ObtainRareItem_Popup_New:_GetP_VehicleSkinTableRow(VehicleID)
  local P_VehicleSkinTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, VehicleID)
  return P_VehicleSkinTableRow or nil
end

function c_UMG_ObtainRareItem_Popup_New:RefreshUIContent()
  self.WidgetBinding.ScaleBox_Vehice_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Weapon_Card_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Img_Character_While_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Img_Character_While_1_Visibility = UE.ESlateVisibility.Collapsed
  if self.CharacterID and self.CharacterID > 0 then
    self:UpdateUIContentByCharacter(self.CharacterID)
  elseif self.MotiveID and self.MotiveID > 0 then
    self:UpdateUIContentByMotive(self.MotiveID)
  elseif self.VehicleID and self.VehicleID > 0 then
    self:UpdateUIContentByVehicle(self.VehicleID)
  elseif self.SkinID and self.SkinID > 0 then
    self:_UpdateUIContentBySkin(self.SkinID)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:RefreshUIContent: CharacterID, MotiveID and VehicleID invalid! CharacterID:%s, MotiveID:%s, VehicleID:%s", self.CharacterID, self.MotiveID, self.VehicleID)
  end
  self:UpdateExtraItemList(self.PreciousAwardData.ExtraAwardList, self.PreciousAwardData.ConvertAwardList)
end

function c_UMG_ObtainRareItem_Popup_New:UpdateExtraItemList(ExtraAwardList, ConvertAwardList)
  self.ItemList = {}
  local Len = _SP.SPUtil.CountTableNum(ExtraAwardList)
  for _, v in pairs(ExtraAwardList) do
    local itemID = tonumber(v.ItemID or v.item_id)
    local itemNum = tonumber(v.Count or v.count)
    if itemID and itemNum then
      local ItemInfo = self.ItemTable[itemID]
      local Rare = 0
      if ItemInfo then
        Rare = ItemInfo.Rare or 1
      end
      self.ItemList[#self.ItemList + 1] = {
        ItemID = itemID,
        ItemNum = itemNum,
        Rare = Rare,
        IsExtraAwardList = true
      }
    end
  end
  Len = _SP.SPUtil.CountTableNum(ConvertAwardList)
  for _, v in pairs(ConvertAwardList) do
    local itemID = tonumber(v.ItemID or v.item_id)
    local itemNum = tonumber(v.Count or v.count)
    if itemID and itemNum then
      local ItemInfo = self.ItemTable[itemID]
      local Rare = 0
      if ItemInfo then
        Rare = ItemInfo.Rare or 1
      end
      self.ItemList[#self.ItemList + 1] = {
        ItemID = itemID,
        ItemNum = itemNum,
        Rare = Rare,
        IsExtraAwardList = false
      }
    end
  end
  table.sort(self.ItemList, function(a, b)
    if a.IsExtraAwardList == b.IsExtraAwardList then
      if a.Rare == b.Rare then
        return a.ItemID > b.ItemID
      else
        return a.Rare > b.Rare
      end
    else
      return not a.IsExtraAwardList
    end
  end)
  if #self.ItemList <= 0 then
    self.WidgetBinding.VFX_R_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.HorizontalBox_0:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.List_Item:BP_SetListItems(#self.ItemList)
    self.WidgetBinding.VFX_R_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.HorizontalBox_0:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter(CharacterID)
  local C_CharacterClientTableRow = self:_GetC_CharacterClientTableRow(CharacterID)
  if not C_CharacterClientTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterClientTableRow is nil! CharacterID:%s", self.CharacterID)
    return
  end
  local P_CharacterTableRow = self:_GetP_CharacterTableRow(CharacterID)
  if not P_CharacterTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: P_CharacterTableRow is nil! CharacterID:%s", self.CharacterID)
    return
  end
  local C_IdentityTableRow = self:_GetC_IdentityTableRow(P_CharacterTableRow.Identity_Type)
  if not C_IdentityTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_IdentityTableRow is nil! P_CharacterTableRow.Identity_Type:%s", P_CharacterTableRow.Identity_Type)
    return
  end
  self.AcquireSequenceID = nil
  self.AcquireMoviePath = nil
  local character_acquire_movie_path = nil ~= self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCharacterAcquireMoviePathFromTable(CharacterID) or nil
  if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R or self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SR then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
    if self.bPlayAcquirePerform then
      if character_acquire_movie_path then
        self.AcquireMoviePath = character_acquire_movie_path
        self:OnPlayVideo()
        self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
        if self.bMoviePlaying and self.bCanSkipAcquirePerform then
          self.RareItemsSystem:ShowSpecialTopSkipUI()
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
        else
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
        end
      elseif C_CharacterClientTableRow.AcquireSequenceID then
        self.AcquireSequenceID = C_CharacterClientTableRow.AcquireSequenceID
        if nil ~= _SP.OwningGameInstance then
          _SP.OwningGameInstance:EnableWorldRendering()
          _SP.Logger.LogWithGFrameNumber("[ObtainRareItems][WorldRendering] Action=Enable Reason=SequenceStart Source=%s Widget=%s", tostring(self.PreciousAwardData.Source), tostring(self.WidgetName))
        end
        self.bSequencePlaying = self.SequencePlayer:TryPlaySequence(CharacterID)
        if self.bSequencePlaying then
          self:_PlayAudioMixOn()
          self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
          self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
          if self.bCanSkipAcquirePerform then
            self.RareItemsSystem:ShowSpecialTopSkipUI()
            _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
          else
            _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
          end
        else
          self:OnMovieOrSequenceEnded()
        end
      else
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterClientTableRow.AcquireMoviePath is nil! C_CharacterClientTableRow.AcquireSequenceID is nil! CharacterID:%s", self.CharacterID)
        self:OnMovieOrSequenceEnded()
      end
    else
      self:OnMovieOrSequenceEnded()
    end
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    self.RareItemsSystem:HideSpecialTopSkipUI()
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 0
    if self.bPlayAcquirePerform and character_acquire_movie_path then
      self.AcquireMoviePath = character_acquire_movie_path
      self:OnPlayStarInAnimation()
      self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
    elseif self.bPlayAcquirePerform and C_CharacterClientTableRow.AcquireSequenceID then
      self.AcquireSequenceID = C_CharacterClientTableRow.AcquireSequenceID
      self:OnPlayStarInAnimation()
      self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
    else
      if self.bPlayAcquirePerform then
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterClientTableRow.AcquireMoviePath is nil! C_CharacterClientTableRow.AcquireSequenceID is nil! CharacterID:%s", self.CharacterID)
      end
      self:OnMovieOrSequenceEnded()
    end
  end
  self.WidgetBinding.Switcher_NameBoard_ActiveWidgetIndex = 0
  local character_img_path = nil ~= self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCharacterImgFromTable(self.CharacterID) or nil
  if character_img_path then
    self.WidgetBinding.UMG_Weapon_Card_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_Character_While_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_Character_While_1_Visibility = UE.ESlateVisibility.Collapsed
    self:LoadIcon(character_img_path, self, self._OnLoadIconAndTexture, self.WidgetBP.Img_Character_While, "Img_Character_While_Visibility")
    self:LoadIcon(character_img_path, self, self._OnLoadIconAndTexture, self.WidgetBP.Img_Character_While_1, "Img_Character_While_1_Visibility")
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterClientTableRow.CharacterImg is nil! CharacterID:%s", self.CharacterID)
  end
  if self.PreciousAwardData.IsNew and self.RedDotUIModule then
    if self.PopupRedDotRegID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PopupRedDotRegID)
      self.PopupRedDotRegID = nil
    end
    local RedDotWidget = self.WidgetBP.UMG_Common_NameBoard_L and self.WidgetBP.UMG_Common_NameBoard_L.UMG_Common_RedDot
    if not RedDotWidget then
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter UMG_Common_NameBoard_L.UMG_Common_RedDot is nil, CharacterID:%s", tostring(self.CharacterID))
    else
      self.PopupRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, RedDotWidget, self.CharacterID)
      self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, self.CharacterID, true)
    end
  end
  if C_CharacterClientTableRow.Title then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Type_Text", C_CharacterClientTableRow.Title)
    self.WidgetBinding.UMG_Common_NameBoard_L_Txt_Type_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterClientTableRow.Title is nil! CharacterID:%s", self.CharacterID)
  end
  if C_CharacterClientTableRow.Name then
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBP.UMG_Common_NameBoard_L.Txt_Name, C_CharacterClientTableRow.Name)
    if not bHasTranslated then
      self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Name_Text", C_CharacterClientTableRow.Name)
    else
      self:SetWidgetLuaBindingValue("UMG_Common_NameBoard_L_Txt_Name_Text", TransContent)
    end
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterClientTableRow.Name is nil! CharacterID:%s", self.CharacterID)
  end
  self.WidgetBP.UMG_Common_NameBoard_L.List_Level:BP_SetListItems(self.PreciousAwardData.Rare)
  if C_IdentityTableRow.IconPath then
    self.WidgetBinding.UMG_Common_NameBoard_L_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    self:LoadIcon(C_IdentityTableRow.IconPath, self, self._OnLoadIcon, self.WidgetBP.UMG_Common_NameBoard_L.Img_Icon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_IdentityTableRow.IconPath is nil! P_CharacterTableRow.Identity_Type:%s", P_CharacterTableRow.Identity_Type)
  end
  if C_IdentityTableRow.Name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Identity_Text", C_IdentityTableRow.Name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_IdentityTableRow.Name is nil! P_CharacterTableRow.Identity_Type:%s", P_CharacterTableRow.Identity_Type)
  end
  local C_CharacterElementTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, tonumber(P_CharacterTableRow.Element_Type))
  if not C_CharacterElementTableRow then
    _SP.Logger.LogCfgError("C_CharacterElementTable", tonumber(P_CharacterTableRow.Element_Type), nil, "c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: C_CharacterElementTableRow is nil! P_CharacterTableRow.Element_Type:%s", P_CharacterTableRow.Element_Type)
    return
  end
  if C_CharacterElementTableRow.ElementIcon then
    self.WidgetBinding.UMG_Common_NameBoard_L_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
    self:LoadIcon(C_CharacterClientTableRow.ElementIcon, self, self._OnLoadIcon, self.WidgetBP.UMG_Common_NameBoard_L.Img_ElementIcon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByCharacter: ElementIcon is nil! Element_Type:%s", P_CharacterTableRow.Element_Type)
  end
end

function c_UMG_ObtainRareItem_Popup_New:_UpdateUIContentBySkin(skin_id)
  _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:_UpdateUIContentBySkin SkinID:%s", tostring(skin_id))
  local player_detail_data_module = self.PlayerDetailDataModule
  local skin_cfg = player_detail_data_module and player_detail_data_module:GetCharacterSkinConfig(skin_id, true) or nil
  if nil == skin_cfg then
    _SP.Logger.LogCfgError("P_CharacterSkinTable", skin_id, nil, "c_UMG_ObtainRareItem_Popup_New:_UpdateUIContentBySkin: skin config not found")
    self:OnMovieOrSequenceEnded()
    return
  end
  self.AcquireSequenceID = nil
  self.AcquireMoviePath = nil
  self.WidgetBinding.Switcher_NameBoard_ActiveWidgetIndex = 0
  self.WidgetBinding.UMG_Common_NameBoard_L_Txt_Type_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Common_NameBoard_L_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Common_NameBoard_L_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.UMG_Common_NameBoard_L.List_Level:BP_SetListItems(self.PreciousAwardData.Rare)
  if skin_cfg.SkinName then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Name_Text", skin_cfg.SkinName)
  end
  local character_name = player_detail_data_module:GetCharacterNameFromTable(skin_cfg.CharacterID)
  self:SetWidgetLuaBindingValue("UMG_Common_NameBoard_L_Txt_Identity_Text", character_name)
  local illustration_path = player_detail_data_module:GetCharacterSkinUnlockIllustrationPath(skin_id)
  if nil ~= illustration_path and "" ~= illustration_path then
    self:LoadIcon(illustration_path, self, self._OnLoadIconAndTexture, self.WidgetBP.Img_Character_While, "Img_Character_While_Visibility")
    self:LoadIcon(illustration_path, self, self._OnLoadIconAndTexture, self.WidgetBP.Img_Character_While_1, "Img_Character_While_1_Visibility")
  else
    _SP.Logger.LogCfgError("P_CharacterSkinTable", skin_id, nil, "c_UMG_ObtainRareItem_Popup_New:_UpdateUIContentBySkin: illustration path not found")
  end
  if self.PreciousAwardData.Rare >= self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 0
  else
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
  end
  if self.bPlayAcquirePerform and type(skin_cfg.UnlockMovie) == "string" and "" ~= skin_cfg.UnlockMovie then
    local movie_path = player_detail_data_module:GetCharacterSkinUnlockMoviePath(skin_id)
    if nil ~= movie_path and "" ~= movie_path then
      self.AcquireMoviePath = movie_path
      if self.PreciousAwardData.Rare >= self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
        self:OnPlayStarInAnimation()
      else
        self:OnPlayVideo()
        if self.bMoviePlaying and self.bCanSkipAcquirePerform then
          self.RareItemsSystem:ShowSpecialTopSkipUI()
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
        else
          _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
        end
      end
      return
    end
  end
  self:OnMovieOrSequenceEnded()
end

function c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive(MotiveID)
  local P_MotiveTableRow = self:_GetP_MotiveTableRow(MotiveID)
  if not P_MotiveTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: P_MotiveTableRow is nil! MotiveID:%s", MotiveID)
    return
  end
  local C_MotiveTableRow = self:_GetC_MotiveTableRow(MotiveID)
  if not C_MotiveTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_MotiveTableRow is nil! MotiveID:%s", MotiveID)
    return
  end
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local motive_acquire_movie_path = nil ~= player_detail_data and player_detail_data:GetMotiveAcquireMoviePathByTableID(MotiveID) or ""
  local motive_surface_path = nil ~= player_detail_data and player_detail_data:GetMotiveSurfacePathByTableID(MotiveID) or ""
  local motive_name = nil ~= player_detail_data and player_detail_data:GetMotiveNameByTableID(MotiveID) or -1
  local C_IdentityTableRow = self:_GetC_IdentityTableRow(P_MotiveTableRow.Identity)
  if not C_IdentityTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_IdentityTableRow is nil! P_MotiveTableRow.Identity:%s", P_MotiveTableRow.Identity)
    return
  end
  self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_1_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_2_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_3_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.AcquireSequenceID = nil
  self.AcquireMoviePath = nil
  if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R or self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SR then
    if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R then
      self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_4_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_5_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_4_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_5_Visibility = UE.ESlateVisibility.Collapsed
    end
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
    if self.bPlayAcquirePerform then
      if "" ~= motive_acquire_movie_path then
        self.AcquireMoviePath = motive_acquire_movie_path
        if not _SP.SPUtil.IsNullOrEmpty(self.AcquireMoviePath) then
          _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive self.AcquireMoviePath:%s", self.AcquireMoviePath)
          self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
          self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(self.AcquireMoviePath, false)
          self.bMoviePlaying = true
          self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
          if self.bCanSkipAcquirePerform then
            self.RareItemsSystem:ShowSpecialTopSkipUI()
            _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
          else
            _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
          end
        else
          _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive MovieFullPath is empty! self.AcquireMoviePath:%s", self.AcquireMoviePath)
          self:OnMovieOrSequenceEnded()
        end
      else
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_MotiveTableRow.AcquireMoviePath is nil! MotiveID:%s", MotiveID)
        self:OnMovieOrSequenceEnded()
      end
    else
      self:OnMovieOrSequenceEnded()
    end
  elseif self.PreciousAwardData.Rare >= self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_4_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Weapon_Card_Weapon_Card_Star_5_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 0
    self.RareItemsSystem:HideSpecialTopSkipUI()
    if self.bPlayAcquirePerform and "" ~= motive_acquire_movie_path then
      self.AcquireMoviePath = motive_acquire_movie_path
    elseif self.bPlayAcquirePerform then
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: SSR C_MotiveTableRow.AcquireMoviePath is nil! MotiveID:%s", MotiveID)
    end
    if self.bPlayAcquirePerform then
      self:OnPlayStarInAnimation()
      self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
    else
      self:OnMovieOrSequenceEnded()
    end
  end
  self.WidgetBinding.Switcher_NameBoard_ActiveWidgetIndex = 1
  if "" ~= motive_surface_path then
    self.WidgetBinding.UMG_Weapon_Card_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Weapon_Card_Icon_Motive_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_Character_While_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_Character_While_1_Visibility = UE.ESlateVisibility.Collapsed
    self:LoadIcon(motive_surface_path, self, self._OnLoadIcon, self.WidgetBP.UMG_Weapon_Card.Icon_Motive)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_MotiveTableRow.SurfacePath is nil! MotiveID:%s", MotiveID)
  end
  if self.PreciousAwardData.IsNew and self.RedDotUIModule then
    if self.PopupRedDotRegID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PopupRedDotRegID)
      self.PopupRedDotRegID = nil
    end
    local RedDotWidget = self.WidgetBP.UMG_Common_NameBoard_S and self.WidgetBP.UMG_Common_NameBoard_S.UMG_Common_RedDot
    if not RedDotWidget then
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive UMG_Common_NameBoard_S.UMG_Common_RedDot is nil, MotiveID:%s", tostring(self.MotiveID))
    else
      self.PopupRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, RedDotWidget, self.MotiveID)
      self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, self.MotiveID, true)
    end
  end
  if -1 ~= motive_name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_S_Txt_Name_Text", motive_name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_MotiveTableRow.Name is nil! MotiveID:%s", MotiveID)
  end
  self.WidgetBP.UMG_Common_NameBoard_S.List_Level:BP_SetListItems(self.PreciousAwardData.Rare)
  if C_IdentityTableRow.IconPath then
    self.WidgetBinding.UMG_Common_NameBoard_S_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    self:LoadIcon(C_IdentityTableRow.IconPath, self, self._OnLoadIcon, self.WidgetBP.UMG_Common_NameBoard_S.Img_Icon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_IdentityTableRow.IconPath is nil! P_MotiveTableRow.Identity:%s", P_MotiveTableRow.Identity)
  end
  if C_IdentityTableRow.Name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_S_Txt_Identity_Text", C_IdentityTableRow.Name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByMotive: C_IdentityTableRow.Name is nil! P_MotiveTableRow.Identity:%s", P_MotiveTableRow.Identity)
  end
end

function c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByVehicle(VehicleID)
  local P_VehicleSkinTableRow = self:_GetP_VehicleSkinTableRow(VehicleID)
  if not P_VehicleSkinTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByVehicle: P_VehicleSkinTableRow is nil! VehicleID:%s", tostring(VehicleID))
    return
  end
  self.AcquireSequenceID = nil
  self.AcquireMoviePath = nil
  self.WidgetBinding.Switcher_NameBoard_ActiveWidgetIndex = 2
  self.WidgetBinding.ScaleBox_Vehice_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if type(P_VehicleSkinTableRow.PopupIconPath) == "string" and P_VehicleSkinTableRow.PopupIconPath ~= "" then
    self:LoadIcon(P_VehicleSkinTableRow.PopupIconPath, self, self._OnLoadIconAndTexture, self.WidgetBP.Img_Vehicle, "Img_Vehicle_Visibility")
    self:LoadIcon(P_VehicleSkinTableRow.PopupIconPath, self, self._OnLoadIconAndTexture, self.WidgetBP.Img_Vehicle_1, "Img_Vehicle_1_Visibility")
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByVehicle: PopupIconPath is nil or empty! VehicleID:%s", tostring(VehicleID))
  end
  if P_VehicleSkinTableRow.SkinName then
    self:SetWidgetLuaBindingLocalizedText("Vehicle_Name_Text_Name_Text", P_VehicleSkinTableRow.SkinName)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByVehicle: SkinName is nil! VehicleID:%s", tostring(VehicleID))
  end
  self:SetWidgetLuaBindingLocalizedText("Vehicle_Name_Text_Vehicle_Text", 1671000022)
  if self.PreciousAwardData.IsNew and self.RedDotUIModule then
    if self.PopupRedDotRegID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PopupRedDotRegID)
      self.PopupRedDotRegID = nil
    end
    local RedDotWidget = self.WidgetBP.Vehicle_Name and self.WidgetBP.Vehicle_Name.UMG_Common_RedDot
    if not RedDotWidget then
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:UpdateUIContentByVehicle Vehicle_Name.UMG_Common_RedDot is nil, VehicleID:%s", tostring(self.VehicleID))
    else
      self.PopupRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, RedDotWidget, self.VehicleID)
      self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, self.VehicleID, true)
    end
  end
  self:OnMovieOrSequenceEnded()
end

function c_UMG_ObtainRareItem_Popup_New:OnMovieLoadFinish()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnMovieLoadFinish [GaCha]")
  self:OnPlayMovie()
end

function c_UMG_ObtainRareItem_Popup_New:OnMovieStartPlay()
  if self.bIsShow and _SP.OwningGameInstance ~= nil then
    _SP.OwningGameInstance:DisableWorldRendering()
    _SP.Logger.LogWithGFrameNumber("[ObtainRareItems][WorldRendering] Action=Disable Reason=MovieStart Source=%s Widget=%s", tostring(self.PreciousAwardData and self.PreciousAwardData.Source), tostring(self.WidgetName))
  end
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnMovieStartPlay [GaCha]")
  self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_ObtainRareItem_Popup_New:OnMoviePlayOver()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnMoviePlayOver [GaCha]")
  self:OnMovieOrSequenceEnded()
end

function c_UMG_ObtainRareItem_Popup_New:OnPlayMovie()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnPlayMovie [GaCha] bMovieLoaded")
  self.WidgetBP.MoviePlayerPanel_BG:SetLooping(false)
  self.WidgetBP.MoviePlayerPanel_BG:Play()
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Visible
  self:_PlayAudioMixOn()
end

function c_UMG_ObtainRareItem_Popup_New:OnSequenceEnded(SequenceID)
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:OnSequenceEnded [GaCha] self.AcquireSequenceID: %s, SequenceID: %s", self.AcquireSequenceID, SequenceID)
  if self.AcquireSequenceID == SequenceID then
    self.bSequencePlaying = false
    self:OnMovieOrSequenceEnded()
  end
end

function c_UMG_ObtainRareItem_Popup_New:SkipLogic()
  _SP.Logger.LogFormat("c_UMG_ObtainRareItem_Popup_New:SkipLogic [GaCha] self.bMoviePlaying: %s", tostring(self.bMoviePlaying))
  _SP.Logger.LogFormat("c_UMG_ObtainRareItem_Popup_New:SkipLogic [GaCha] self.bSequencePlaying: %s", tostring(self.bSequencePlaying))
  if self.bMoviePlaying then
    if not self.bCanSkipAcquirePerform then
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:SkipLogic: [GaCha] movie acquire perform cannot skip")
      return
    end
    self.bMoviePlaying = false
    self.WidgetBP.MoviePlayerPanel_BG:Close()
    self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Collapsed
    self:OnMovieOrSequenceEnded()
    return
  end
  if self.bSequencePlaying then
    if not self.bCanSkipAcquirePerform then
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:SkipLogic: [GaCha] sequence acquire perform cannot skip")
      return
    end
    self.bSequencePlaying = false
    self.SequencePlayer:TryStopSequence()
    self:OnMovieOrSequenceEnded()
    return
  end
  self.WidgetBP:StopAllAnimations()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.RareItemsSystem:OnSkipCurrentRareItem()
end

function c_UMG_ObtainRareItem_Popup_New:BindEvent_Btn_Continue_OnClicked()
  if self.bMoviePlaying or self.bSequencePlaying then
    _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:BindEvent_Btn_Continue_OnClicked: [GaCha] bStarAnimationPlaying or bMoviePlaying or bSequencePlaying is true")
    return
  end
  _SP.Logger.LogFormat("c_UMG_ObtainRareItem_Popup_New:BindEvent_Btn_Continue_OnClicked")
  self.WidgetBP:StopAllAnimations()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.RareItemsSystem:OnDisplayRareItemComplete()
end

function c_UMG_ObtainRareItem_Popup_New:_PlayAudioMixOn()
  if self.bAudioMixOn then
    return
  end
  self.bAudioMixOn = true
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if AudioStateIDs and AudioStateIDs.Audio_Mix_On and AudioStateIDs.Audio_Mix_On > 0 then
    _SP.AudioUtil.PlayAudioAt2DAsync(AudioStateIDs.Audio_Mix_On)
  end
end

function c_UMG_ObtainRareItem_Popup_New:_PlayAudioMixOff()
  if not self.bAudioMixOn then
    return
  end
  self.bAudioMixOn = false
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if AudioStateIDs and AudioStateIDs.Audio_Mix_Off and AudioStateIDs.Audio_Mix_Off > 0 then
    _SP.AudioUtil.PlayAudioAt2DAsync(AudioStateIDs.Audio_Mix_Off)
  end
end

function c_UMG_ObtainRareItem_Popup_New:_PlayAudioCloseStop()
  local AudioIDs = self.ParentSubModule.SubModuleConfig.AudioIDs
  if AudioIDs and AudioIDs.Audio_Stop_OnClose and AudioIDs.Audio_Stop_OnClose > 0 then
    _SP.AudioUtil.PlayAudioAt2DAsync(AudioIDs.Audio_Stop_OnClose)
  end
end

function c_UMG_ObtainRareItem_Popup_New:_PlayAcquireBgm()
  if self.bAcquireBgmPlayed then
    return
  end
  self.bAcquireBgmPlayed = false
  local AcquireAudioIDs
  if self.CharacterID and self.CharacterID > 0 then
    if not self.bPlayAcquirePerform then
      _SP.Logger.LogFormat("[ObtainRareItems] _PlayAcquireBgm skipped ItemID:%s CharacterID:%s bPlayAcquirePerform:%s", tostring(self.PreciousAwardData.ItemID), tostring(self.CharacterID), tostring(self.bPlayAcquirePerform))
      return
    end
    local C_CharacterClientTableRow = self:_GetC_CharacterClientTableRow(self.CharacterID)
    if C_CharacterClientTableRow then
      AcquireAudioIDs = C_CharacterClientTableRow.AcquireAudioIDs
    else
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:_PlayAcquireBgm C_CharacterClientTable row not found! CharacterID:%s", tostring(self.CharacterID))
    end
  elseif self.MotiveID and self.MotiveID > 0 then
    if not self.bPlayAcquirePerform then
      _SP.Logger.LogFormat("[ObtainRareItems] _PlayAcquireBgm skipped ItemID:%s MotiveID:%s bPlayAcquirePerform:%s", tostring(self.PreciousAwardData.ItemID), tostring(self.MotiveID), tostring(self.bPlayAcquirePerform))
      return
    end
    local C_MotiveTableRow = self:_GetC_MotiveTableRow(self.MotiveID)
    if C_MotiveTableRow then
      AcquireAudioIDs = C_MotiveTableRow.AcquireAudioIDs
    else
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_New:_PlayAcquireBgm C_MotiveTable row not found! MotiveID:%s", tostring(self.MotiveID))
    end
  end
  local AudioCharacterIDs = self.ParentSubModule.SubModuleConfig.AudioCharacterIDs
  if AcquireAudioIDs then
    for _, AudioId in pairs(AcquireAudioIDs) do
      if AudioId and AudioId > 0 then
        if self.CharacterID and self.CharacterID > 0 and AudioId >= AudioCharacterIDs.Audio_Character_Min and AudioId <= AudioCharacterIDs.Audio_Character_Max then
          _SP.AudioUtil.PlayConversionAudioAt2DAsync(self.CharacterID, AudioId)
        else
          _SP.AudioUtil.PlayAudioAt2DAsync(AudioId)
        end
        self.bAcquireBgmPlayed = true
      end
    end
  end
end

function c_UMG_ObtainRareItem_Popup_New:_StopBgm()
  if not self.bAcquireBgmPlayed then
    return
  end
  self.bAcquireBgmPlayed = false
  local SMC = self.ParentSubModule.SubModuleConfig
  local AudioIDs = SMC.AudioIDs
  if AudioIDs and AudioIDs.Audio_Stop_AcquireBGM and AudioIDs.Audio_Stop_AcquireBGM > 0 then
    _SP.AudioUtil.PlayAudioAt2DAsync(AudioIDs.Audio_Stop_AcquireBGM)
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self:BindEvent_Btn_Continue_OnClicked()
    return true
  end
  return false
end

function c_UMG_ObtainRareItem_Popup_New:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Continue_Text", 1000002004)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_Continue_Text", 1971000008)
  end
end

function c_UMG_ObtainRareItem_Popup_New:OnCommonInEnableInput()
  _SP.Logger.LogWithGFrameNumber("c_UMG_ObtainRareItem_Popup_New:OnCommonInEnableInput self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_ObtainRareItem_Popup_New")
    self.BDisableInput = false
    if self.DisplayItemLength > 1 then
      self.RareItemsSystem:ShowSpecialTopSkipUI()
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
    else
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
    end
  end
end

return c_UMG_ObtainRareItem_Popup_New
