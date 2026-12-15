local c_UMG_ObtainRareItem_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ItemBgType = _SP.DataManager.DataEnumTypeConfig.ItemBgType

function c_UMG_ObtainRareItem_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Character_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Character_While_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Weapon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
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
    BG_FX_Switch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_Light_Switch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_LoadingBlack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ObtainRareItemsPopupModule = self.ParentSubModule
  self.RareItemsSystem = self.ObtainRareItemsPopupModule:GetRareItemsSystem()
  self.SequencePlayer = self.ObtainRareItemsPopupModule:GetSequencePlayer()
  self.BindID_MovieLoadFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.BindID_MovieStartPlay = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieStartPlay, self, self.OnMovieStartPlay)
  self.BindID_MoviePlayOver = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMoviePlayOver, self, self.OnMoviePlayOver)
  self.BindID_SequenceEnded = self.SequencePlayer:RegisterOnSequenceEnded(self, self.OnSequenceEnded)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.ListStarHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Common_NameBoard_L.List_Level.BP_OnEntryInitialized, self, self._OnListStarEntryInitialized)
  self.ListStarReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_NameBoard_L.List_Level.BP_OnEntryReleased, self, self._OnListStarEntryReleased)
  self.ListStarMotiveHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Common_NameBoard_S.List_Level.BP_OnEntryInitialized, self, self._OnListStarMotiveEntryInitialized)
  self.ListStarMotiveReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_NameBoard_S.List_Level.BP_OnEntryReleased, self, self._OnListStarMotiveEntryReleased)
  self.EntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Item.BP_OnEntryInitialized, self, self._OnItemEntryInitialized)
  self.EntryInitReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Item.BP_OnEntryReleased, self, self._OnItemEntryReleased)
  self.WidgetBinding.Panel_Character_Visibility = UE.ESlateVisibility.Hidden
  self.ItemClickHandle = {}
  self.ItemList = {}
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.bAudioMixOn = false
  self.bAcquireBgmPlayed = false
  self:SetWidgetLuaBindingLocalizedText("Txt_Continue_Text", 1971000008)
end

function c_UMG_ObtainRareItem_Popup:OnUnInitialize()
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
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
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
end

function c_UMG_ObtainRareItem_Popup:OnShow()
  self.bStarAnimationPlaying = false
  self.bMoviePlaying = false
  self.bSequencePlaying = false
  self.bAudioMixOn = false
  self.bAcquireBgmPlayed = false
  self.DisplayItemLength = self.RareItemsSystem:GetDisplayItemLength()
  self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Hidden
  self.PreciousAwardData = self.RareItemsSystem:GetPreciousAwardData()
  self.CharacterID = self.PreciousAwardData.CharacterID
  self.MotiveID = self.PreciousAwardData.MotiveID
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Panel_Character_Visibility = UE.ESlateVisibility.Hidden
  self:RefreshUIContent()
  self:_PlayAcquireBgm()
end

function c_UMG_ObtainRareItem_Popup:OnHidden()
  if self.bMoviePlaying then
    self.WidgetBP.MoviePlayerPanel_BG:Pause()
    self.WidgetBP.MoviePlayerPanel_BG:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  if self.bSequencePlaying then
    self.bSequencePlaying = false
    self.SequencePlayer:TryStopSequence()
  end
  self:_PlayAudioMixOff()
  self:_StopBgm()
  self.bAudioMixOn = false
  self.bAcquireBgmPlayed = false
  self.AcquireMoviePath = nil
end

function c_UMG_ObtainRareItem_Popup:_OnItemEntryInitialized(DelegateID, ItemIndex, Widget)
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
  if "" ~= ItemIconPath then
    self.IconLoader:LoadIcon(ItemIconPath, self, self._OnLoadIcon, ItemUI.ItemContent.Img_Item)
  end
  if "" ~= RareIconPath then
    self.IconLoader:LoadIcon(RareIconPath, self, self._OnLoadIcon, ItemUI.ItemContent.Img_Bg_Quality)
  end
  ItemUI.ItemContent.Txt_Num:SetText(Num)
  if IsExtraAwardList then
    Widget.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ExtraAward_View))
  else
    Widget.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ConvertAward_View))
  end
end

function c_UMG_ObtainRareItem_Popup:_OnItemEntryReleased(DelegateID)
  local num = self.WidgetBP.List_Item:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.List_Item:GetEntryWidgetFromItem(i - 1)
    if not widget and self.ItemClickHandle[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickHandle[i])
      self.ItemClickHandle[i] = nil
    end
  end
end

function c_UMG_ObtainRareItem_Popup:_OnRewardItemClicked(DataIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:_OnRewardItemClicked : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:_OnRewardItemClicked : PopupSystem is nil")
    return
  end
  local ItemData = self.ItemList[DataIndex]
  if not ItemData then
    return
  end
  local ItemListIds = {
    ItemData.ItemID
  }
  local ItemNumList = {
    ItemData.ItemNum
  }
  local args = {
    ItemListIds = ItemListIds,
    CurClickIndex = 1,
    ItemNumList = ItemNumList
  }
  PopupSystem:OnShowPropsTips(args)
end

function c_UMG_ObtainRareItem_Popup:_OnListStarEntryInitialized(DelegateID, ItemIndex, Widget)
end

function c_UMG_ObtainRareItem_Popup:_OnListStarEntryReleased(DelegateID)
end

function c_UMG_ObtainRareItem_Popup:_OnListStarMotiveEntryInitialized(DelegateID, ItemIndex, Widget)
end

function c_UMG_ObtainRareItem_Popup:_OnListStarMotiveEntryReleased(DelegateID)
end

function c_UMG_ObtainRareItem_Popup:_OnLoadIcon(Image, widget)
  if Image and widget then
    widget:SetBrushFromTexture(Image, true)
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ObtainRareItem_Popup:OnMovieOrSequenceEnded()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnMovieOrSequenceEnded")
  self:_PlayAudioMixOff()
  self:_StopBgm()
  self.bSequencePlaying = false
  self.bMoviePlaying = false
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Hidden
  self:OnShowUIContent()
end

function c_UMG_ObtainRareItem_Popup:OnPlayStarInAnimation()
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
  self.bStarAnimationPlaying = true
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_ObtainRareItem_Popup:OnStarInAnimationEnd()
  self.bStarAnimationPlaying = false
  if self.AcquireMoviePath then
    local MovieFullPath = self.CharacterAcquireMoviePath or _SP.PathUtil.GetMoviePath(self.AcquireMoviePath)
    if not _SP.SPUtil.IsNullOrEmpty(MovieFullPath) then
      self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(MovieFullPath, false)
      self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnStarInAnimationEnd self.AcquireMoviePath:%s MovieFullPath:%s ", self.AcquireMoviePath, MovieFullPath)
    else
      _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:OnStarInAnimationEnd MovieFullPath is nil! self.AcquireMoviePath:%s", self.AcquireMoviePath)
      self:OnPlayStartOutAnimation()
    end
  else
    self:OnPlayStartOutAnimation()
  end
end

function c_UMG_ObtainRareItem_Popup:OnPlayStartOutAnimation()
  local Args = {
    WidgetBP = self.WidgetBP,
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnStarOutAnimationEnd,
    AnimationName = "Star_Out_New",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_ObtainRareItem_Popup:OnStarOutAnimationEnd()
  self:OnShowUIContent()
end

function c_UMG_ObtainRareItem_Popup:OnShowUIContent()
  self.WidgetBinding.Panel_Character_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local AnimationName = "Blue_In"
  if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R then
    AnimationName = "Blue_In"
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SR then
    AnimationName = "Purple_In"
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    AnimationName = "Gold_In"
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:OnShowUIContent self.PreciousAwardData.Rare not valid! self.PreciousAwardData.Rare: %s", self.PreciousAwardData.Rare)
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
  self.bStarAnimationPlaying = true
  self:PlayUserWidgetAnimation(Args)
  if self.DisplayItemLength > 1 then
    self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:_PlayAudioMixOff()
end

function c_UMG_ObtainRareItem_Popup:OnContentAnimationEnd()
  self.bStarAnimationPlaying = false
end

function c_UMG_ObtainRareItem_Popup:_GetC_CharacterClientTableRow(CharacterID)
  local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
  return C_CharacterClientTableRow or nil
end

function c_UMG_ObtainRareItem_Popup:_GetP_CharacterTableRow(CharacterID)
  local P_CharacterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
  return P_CharacterTableRow or nil
end

function c_UMG_ObtainRareItem_Popup:_GetC_IdentityTableRow(Indetity_Type)
  local C_IdentityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, Indetity_Type)
  return C_IdentityTableRow or nil
end

function c_UMG_ObtainRareItem_Popup:_GetP_MotiveTableRow(MotiveID)
  local P_MotiveTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, MotiveID)
  return P_MotiveTableRow or nil
end

function c_UMG_ObtainRareItem_Popup:_GetC_MotiveTableRow(MotiveID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local C_MotiveTableRow = nil ~= ItemTableReader and ItemTableReader:GetMotiveUIConfig(MotiveID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveTable, MotiveID)
  return C_MotiveTableRow or nil
end

function c_UMG_ObtainRareItem_Popup:RefreshUIContent()
  self.WidgetBP.Img_Weapon:SetVisibility(UE.ESlateVisibility.Hidden)
  self.WidgetBP.Img_Character_While:SetVisibility(UE.ESlateVisibility.Hidden)
  if self.CharacterID > 0 then
    self:UpdateUIContentByCharacter(self.CharacterID)
  elseif self.MotiveID > 0 then
    self:UpdateUIContentByMotive(self.MotiveID)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:RefreshUIContent: CharacterID and MotiveID invalid! CharacterID:%s, MotiveID:%s", self.CharacterID, self.MotiveID)
  end
  self:UpdateExtraItemList(self.PreciousAwardData.ExtraAwardList, self.PreciousAwardData.ConvertAwardList)
end

function c_UMG_ObtainRareItem_Popup:UpdateExtraItemList(ExtraAwardList, ConvertAwardList)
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
  self.WidgetBP.List_Item:BP_SetListItems(#self.ItemList)
  if #self.ItemList <= 0 then
    self.WidgetBP.VFX_R:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.VFX_R:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter(CharacterID)
  local C_CharacterClientTableRow = self:_GetC_CharacterClientTableRow(CharacterID)
  if not C_CharacterClientTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterClientTableRow is nil! CharacterID:%s", self.CharacterID)
    return
  end
  local P_CharacterTableRow = self:_GetP_CharacterTableRow(CharacterID)
  if not P_CharacterTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: P_CharacterTableRow is nil! CharacterID:%s", self.CharacterID)
    return
  end
  local C_IdentityTableRow = self:_GetC_IdentityTableRow(P_CharacterTableRow.Identity_Type)
  if not C_IdentityTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_IdentityTableRow is nil! P_CharacterTableRow.Identity_Type:%s", P_CharacterTableRow.Identity_Type)
    return
  end
  self.AcquireSequenceID = nil
  self.AcquireMoviePath = nil
  self.CharacterAcquireMoviePath = nil
  local character_acquire_movie_path = nil ~= self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCharacterAcquireMoviePathFromTable(CharacterID) or nil
  if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
    self:OnShowUIContent()
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SR then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
    if self.PreciousAwardData.IsNew then
      if C_CharacterClientTableRow.AcquireSequenceID then
        self.AcquireSequenceID = C_CharacterClientTableRow.AcquireSequenceID
        self.bSequencePlaying = self.SequencePlayer:TryPlaySequence(CharacterID)
        if self.bSequencePlaying then
          self:_PlayAudioMixOn()
          self:OnPlayStartOutAnimation()
          self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
        else
          self:OnMovieOrSequenceEnded()
        end
      else
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterClientTableRow.AcquireSequenceID is nil! CharacterID:%s", self.CharacterID)
        self:OnMovieOrSequenceEnded()
      end
    else
      self:OnShowUIContent()
    end
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 0
    self:OnPlayStarInAnimation()
    if character_acquire_movie_path then
      self.AcquireMoviePath = C_CharacterClientTableRow.AcquireMoviePath
      self.CharacterAcquireMoviePath = character_acquire_movie_path
    else
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterClientTableRow.AcquireMoviePath is nil! CharacterID:%s", self.CharacterID)
    end
  end
  self.WidgetBinding.Switcher_NameBoard_ActiveWidgetIndex = 0
  local character_img_path = nil ~= self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCharacterImgFromTable(CharacterID) or nil
  if character_img_path then
    self.WidgetBinding.Img_Weapon_Visibility = UE.ESlateVisibility.Hidden
    self.WidgetBinding.Img_Character_While_Visibility = UE.ESlateVisibility.Hidden
    self.IconLoader:LoadIcon(character_img_path, self, self._OnLoadIcon, self.WidgetBP.Img_Character_While)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterClientTableRow.CharacterImg is nil! CharacterID:%s", self.CharacterID)
  end
  if C_CharacterClientTableRow.Title then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Type_Text", C_CharacterClientTableRow.Title)
    self.WidgetBinding.UMG_Common_NameBoard_L_Txt_Type_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterClientTableRow.Title is nil! CharacterID:%s", self.CharacterID)
  end
  if C_CharacterClientTableRow.Name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Name_Text", C_CharacterClientTableRow.Name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterClientTableRow.Name is nil! CharacterID:%s", self.CharacterID)
  end
  self.WidgetBP.UMG_Common_NameBoard_L.List_Level:BP_SetListItems(self.PreciousAwardData.Rare)
  if C_IdentityTableRow.IconPath then
    self.WidgetBinding.UMG_Common_NameBoard_L_Img_Icon_Visibility = UE.ESlateVisibility.Hidden
    self.IconLoader:LoadIcon(C_IdentityTableRow.IconPath, self, self._OnLoadIcon, self.WidgetBP.UMG_Common_NameBoard_L.Img_Icon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_IdentityTableRow.IconPath is nil! P_CharacterTableRow.Identity_Type:%s", P_CharacterTableRow.Identity_Type)
  end
  if C_IdentityTableRow.Name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_L_Txt_Identity_Text", C_IdentityTableRow.Name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_IdentityTableRow.Name is nil! P_CharacterTableRow.Identity_Type:%s", P_CharacterTableRow.Identity_Type)
  end
  local C_CharacterElementTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, tonumber(P_CharacterTableRow.Element_Type))
  if not C_CharacterElementTableRow then
    _SP.Logger.LogCfgError("C_CharacterElementTable", tonumber(P_CharacterTableRow.Element_Type), nil, "c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_CharacterElementTableRow is nil! P_CharacterTableRow.Element_Type:%s", P_CharacterTableRow.Element_Type)
    return
  end
  if C_CharacterElementTableRow.ElementIcon then
    self.WidgetBinding.UMG_Common_NameBoard_L_Img_ElementIcon_Visibility = UE.ESlateVisibility.Hidden
    self.IconLoader:LoadIcon(C_CharacterClientTableRow.ElementIcon, self, self._OnLoadIcon, self.WidgetBP.UMG_Common_NameBoard_L.Img_ElementIcon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: ElementIcon is nil! Element_Type:%s", P_CharacterTableRow.Element_Type)
  end
end

function c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive(MotiveID)
  local P_MotiveTableRow = self:_GetP_MotiveTableRow(MotiveID)
  if not P_MotiveTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive: P_MotiveTableRow is nil! MotiveID:%s", MotiveID)
    return
  end
  local C_MotiveTableRow = self:_GetC_MotiveTableRow(MotiveID)
  if not C_MotiveTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive: C_MotiveTableRow is nil! MotiveID:%s", MotiveID)
    return
  end
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local motive_acquire_movie_path = nil ~= player_detail_data and player_detail_data:GetMotiveAcquireMoviePathByTableID(MotiveID) or ""
  local motive_icon_path = nil ~= player_detail_data and player_detail_data:GetMotiveIconPathByTableID(MotiveID) or ""
  local motive_name = nil ~= player_detail_data and player_detail_data:GetMotiveNameByTableID(MotiveID) or -1
  local C_IdentityTableRow = self:_GetC_IdentityTableRow(P_MotiveTableRow.Identity)
  if not C_IdentityTableRow then
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive: C_IdentityTableRow is nil! P_MotiveTableRow.Identity:%s", P_MotiveTableRow.Identity)
    return
  end
  self.AcquireMoviePath = nil
  if self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.R then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
    if self.PreciousAwardData.IsNew then
      if "" ~= motive_acquire_movie_path then
        self.AcquireMoviePath = motive_acquire_movie_path
        self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
        local MovieFullPath = motive_acquire_movie_path
        self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(MovieFullPath, false)
        _SP.Logger.LogFormat("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive self.AcquireMoviePath:%s MovieFullPath:%s", self.AcquireMoviePath, MovieFullPath)
      else
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive: C_MotiveTableRow.AcquireMoviePath is nil! MotiveID:%s", MotiveID)
        self:OnShowUIContent()
      end
    else
      self:OnShowUIContent()
    end
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SR then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 1
    if self.PreciousAwardData.IsNew then
      if "" ~= motive_acquire_movie_path then
        self.AcquireMoviePath = motive_acquire_movie_path
        self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Visible
        local MovieFullPath = motive_acquire_movie_path
        self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(MovieFullPath, false)
        _SP.Logger.LogFormat("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive self.AcquireMoviePath:%s MovieFullPath:%s", self.AcquireMoviePath, MovieFullPath)
      else
        _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:UpdateUIContentByMotive: C_MotiveTableRow.AcquireMoviePath is nil! MotiveID:%s", MotiveID)
        self:OnShowUIContent()
      end
    else
      self:OnShowUIContent()
    end
  elseif self.PreciousAwardData.Rare == self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR then
    self.WidgetBinding.Top_Light_Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.BG_FX_Switch_ActiveWidgetIndex = 0
    self:OnPlayStarInAnimation()
    if "" ~= motive_acquire_movie_path then
      self.AcquireMoviePath = motive_acquire_movie_path
    else
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: SSR C_MotiveTableRow.AcquireMoviePath is nil! MotiveID:%s", MotiveID)
    end
  end
  self.WidgetBinding.Switcher_NameBoard_ActiveWidgetIndex = 1
  if "" ~= motive_icon_path then
    self.WidgetBinding.Img_Weapon_Visibility = UE.ESlateVisibility.Hidden
    self.WidgetBinding.Img_Character_While_Visibility = UE.ESlateVisibility.Hidden
    self.IconLoader:LoadIcon(motive_icon_path, self, self._OnLoadIcon, self.WidgetBP.Img_Weapon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_MotiveTableRow.IconPath is nil! MotiveID:%s", MotiveID)
  end
  if -1 ~= motive_name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_S_Txt_Name_Text", motive_name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_MotiveTableRow.Name is nil! MotiveID:%s", MotiveID)
  end
  self.WidgetBP.UMG_Common_NameBoard_S.List_Level:BP_SetListItems(self.PreciousAwardData.Rare)
  if C_IdentityTableRow.IconPath then
    self.WidgetBinding.UMG_Common_NameBoard_S_Img_Icon_Visibility = UE.ESlateVisibility.Hidden
    self.IconLoader:LoadIcon(C_IdentityTableRow.IconPath, self, self._OnLoadIcon, self.WidgetBP.UMG_Common_NameBoard_S.Img_Icon)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_IdentityTableRow.IconPath is nil! P_MotiveTableRow.Identity:%s", P_MotiveTableRow.Identity)
  end
  if C_IdentityTableRow.Name then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_NameBoard_S_Txt_Identity_Text", C_IdentityTableRow.Name)
  else
    _SP.Logger.LogError("c_UMG_ObtainRareItem_Popup:UpdateUIContentByCharacter: C_IdentityTableRow.Name is nil! P_MotiveTableRow.Identity:%s", P_MotiveTableRow.Identity)
  end
end

function c_UMG_ObtainRareItem_Popup:OnMovieLoadFinish()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnMovieLoadFinish [GaCha]")
  self:OnPlayStartOutAnimation()
  self:OnPlayMovie()
end

function c_UMG_ObtainRareItem_Popup:OnMovieStartPlay()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnMovieStartPlay [GaCha]")
  self.bMoviePlaying = true
  self.WidgetBinding.Img_LoadingBlack_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_ObtainRareItem_Popup:OnMoviePlayOver()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnMoviePlayOver [GaCha]")
  self.bMoviePlaying = false
  self:OnMovieOrSequenceEnded()
end

function c_UMG_ObtainRareItem_Popup:OnPlayMovie()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnPlayMovie [GaCha] bMovieLoaded")
  self.WidgetBP.MoviePlayerPanel_BG:SetLooping(false)
  self.WidgetBP.MoviePlayerPanel_BG:Play()
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:_PlayAudioMixOn()
end

function c_UMG_ObtainRareItem_Popup:OnSequenceEnded(SequenceID)
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:OnSequenceEnded [GaCha] self.AcquireSequenceID: %s, SequenceID: %s", self.AcquireSequenceID, SequenceID)
  if self.AcquireSequenceID == SequenceID then
    self.bSequencePlaying = false
    self:OnMovieOrSequenceEnded()
  end
end

function c_UMG_ObtainRareItem_Popup:BindEvent_Btn_Skip_ButtonClickedEvent()
  self.WidgetBP:StopAllAnimations()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.RareItemsSystem:OnSkipCurrentRareItem()
end

function c_UMG_ObtainRareItem_Popup:BindEvent_Btn_Continue_OnClicked()
  if self.bMoviePlaying or self.bSequencePlaying then
    _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:BindEvent_Btn_Continue_OnClicked: [GaCha] bStarAnimationPlaying or bMoviePlaying or bSequencePlaying is true")
    return
  end
  self.WidgetBP:StopAllAnimations()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.RareItemsSystem:OnDisplayRareItemComplete()
end

function c_UMG_ObtainRareItem_Popup:_PlayAudioMixOn()
  if self.bAudioMixOn then
    return
  end
  self.bAudioMixOn = true
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if not (AudioStateIDs and AudioStateIDs.Audio_Mix_On) or AudioStateIDs.Audio_Mix_On > 0 then
  end
end

function c_UMG_ObtainRareItem_Popup:_PlayAudioMixOff()
  if not self.bAudioMixOn then
    return
  end
  self.bAudioMixOn = false
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if not (AudioStateIDs and AudioStateIDs.Audio_Mix_Off) or AudioStateIDs.Audio_Mix_Off > 0 then
  end
end

function c_UMG_ObtainRareItem_Popup:_PlayAcquireBgm()
  if self.bAcquireBgmPlayed then
    return
  end
  self.bAcquireBgmPlayed = false
  local AcquireAudioIDs
  if self.CharacterID and self.CharacterID > 0 then
    local C_CharacterClientTableRow = self:_GetC_CharacterClientTableRow(self.CharacterID)
    if C_CharacterClientTableRow then
      AcquireAudioIDs = C_CharacterClientTableRow.AcquireAudioIDs
    else
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:_PlayAcquireBgm C_CharacterClientTable row not found! CharacterID:%s", tostring(self.CharacterID))
    end
  elseif self.MotiveID and self.MotiveID > 0 then
    local C_MotiveTableRow = self:_GetC_MotiveTableRow(self.MotiveID)
    if C_MotiveTableRow then
      AcquireAudioIDs = C_MotiveTableRow.AcquireAudioIDs
    else
      _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup:_PlayAcquireBgm C_MotiveTable row not found! MotiveID:%s", tostring(self.MotiveID))
    end
  end
  local AudioCharacterIDs = self.ParentSubModule.SubModuleConfig.AudioCharacterIDs
  if AcquireAudioIDs then
    for _, AudioId in pairs(AcquireAudioIDs) do
      if AudioId and AudioId > 0 then
        if self.CharacterID and self.CharacterID > 0 and AudioId >= AudioCharacterIDs.Audio_Character_Min and AudioId <= AudioCharacterIDs.Audio_Character_Max then
          _SP.AudioUtil.PlayConversionAudioAt2DSync(self.CharacterID, AudioId)
        else
        end
        self.bAcquireBgmPlayed = true
      end
    end
  end
end

function c_UMG_ObtainRareItem_Popup:_StopBgm()
  if not self.bAcquireBgmPlayed then
    return
  end
  self.bAcquireBgmPlayed = false
  local SMC = self.ParentSubModule.SubModuleConfig
  local AudioIDs = SMC.AudioIDs
  if not (AudioIDs and AudioIDs.Audio_Stop_AcquireBGM) or AudioIDs.Audio_Stop_AcquireBGM > 0 then
  end
end

return c_UMG_ObtainRareItem_Popup
