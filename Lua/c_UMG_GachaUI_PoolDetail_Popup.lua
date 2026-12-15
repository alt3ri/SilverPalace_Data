local c_UMG_GachaUI_PoolDetail_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_PoolDetail_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Popup_Top_Left_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GachaUISystem = self.ParentSubModule:GetGachaUISystem()
  if not self.GachaUISystem then
    _SP.Logger.LogWarn("c_UMG_GachaUI_PoolDetail_Popup:OnInitialize GachaUISystem is nil!")
    return
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.ViewType = 0
  self.TabClickBind = {}
  self.ButtonListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Content.BP_OnEntryInitialized, self, self.OnEntryButtonInitialized)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Left_TextBlock_Title_Text", self.ParentSubModule.SubModuleConfig.LocID.DetailTitle)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_GachaUI_PoolDetail_Popup:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.ViewType = 0
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind = nil
  if self.ButtonListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ButtonListHandle)
    self.ButtonListHandle = nil
  end
  if self.SSRCharactersListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SSRCharactersListHandle)
    self.SSRCharactersListHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.SSRMotivesListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SSRMotivesListHandle)
    self.SSRMotivesListHandle = nil
  end
  if self.SRCharactersListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SRCharactersListHandle)
    self.SRCharactersListHandle = nil
  end
  if self.SRMotivesListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SRMotivesListHandle)
    self.SRMotivesListHandle = nil
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:OnShow()
  self.CurPage = nil
  self.CurPoolID = self.GachaUISystem:GetCurrentPoolID()
  local IsPermanent = self.GachaUISystem:GetIsPermanent(self.CurPoolID)
  if IsPermanent then
    self.ViewType = self.ParentSubModule.SubModuleConfig.EPopType.Normal
  else
    self.ViewType = self.ParentSubModule.SubModuleConfig.EPopType.Up
  end
  if self.ViewType == self.ParentSubModule.SubModuleConfig.EPopType.Up then
    self.WidgetBinding.UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = 1
    self:InitFillList()
    self.CurPage = 1
    self:ChangePage()
  else
    self.WidgetBinding.UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = 0
    self.CurPage = 2
    self.WidgetBP.List_Content:SetEntryList({
      0,
      1,
      3,
      1,
      3,
      1,
      3,
      4,
      1,
      3,
      4,
      1,
      3,
      4
    })
  end
  self.GachaUISystem:TrackDataReport_Gacha_GachaDescContent({
    gacha_id = self.CurPoolID,
    gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID),
    desc_content = self.CurPage
  })
end

function c_UMG_GachaUI_PoolDetail_Popup:OnHidden()
  self.CurPage = nil
  if self.SSRListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SSRListHandle)
    self.SSRListHandle = nil
  end
  if self.SRListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SRListHandle)
    self.SRListHandle = nil
  end
  if self.RListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RListHandle)
    self.RListHandle = nil
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:InitFillList()
  self.WidgetBP.UMG_Popup_Top_Left.UMG_Common_Tab_Switch.List_Tab:SetItemsNum(2)
  for i = 1, 2 do
    local widget = self.WidgetBP.UMG_Popup_Top_Left.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:OnTabEntryInitialized(i, widget)
    else
      _SP.Logger.LogWarn("c_UMG_GachaUI_PoolDetail_Popup:InitFillList widget is nil.")
    end
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:OnTabEntryInitialized(Index, Widget)
  if 1 == Index then
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.UpTitle)
    Widget.Txt_Title:SetText(Text)
  else
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.DetailTitle)
    Widget.Txt_Title:SetText(Text)
  end
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
  self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabClick, Index)
  _SP.UIManager:SetNavigationContextId(Widget, 0)
end

function c_UMG_GachaUI_PoolDetail_Popup:OnTabClick(DelegateID, Index)
  if Index == self.CurPage then
    return
  end
  self.CurPage = Index
  self.GachaUISystem:TrackDataReport_Gacha_GachaDescContent({
    gacha_id = self.CurPoolID,
    gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID),
    desc_content = Index
  })
  self:ChangePage()
  self:StopAnimation("Switch")
  self:PlayAnimation("Switch")
end

function c_UMG_GachaUI_PoolDetail_Popup:ChangePage()
  local ItemsNum = self.WidgetBP.UMG_Popup_Top_Left.UMG_Common_Tab_Switch.List_Tab:GetItemsNum()
  for i = 1, ItemsNum do
    local EntryWidget = self.WidgetBP.UMG_Popup_Top_Left.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if EntryWidget then
      EntryWidget:WBPSetSelect(i == self.CurPage)
    end
  end
  if 1 == self.CurPage then
    self.WidgetBP.List_Content:SetEntryList({
      0,
      2,
      5,
      2,
      5
    })
  elseif 2 == self.CurPage then
    self.WidgetBP.List_Content:SetEntryList({
      0,
      1,
      3,
      1,
      3,
      1,
      3,
      4,
      1,
      3,
      4,
      1,
      3,
      4
    })
  end
end

local function InitializeGachaList(self, rarity, widget, config)
  local getDetailFunc = "GetDetail" .. rarity .. "Items"
  local getCharactersFunc = "Get" .. rarity .. "Characters"
  local getMotivesFunc = "Get" .. rarity .. "Motives"
  local DetailItems = self.GachaUISystem[getDetailFunc](self.GachaUISystem, self.CurPoolID)
  if not DetailItems or #DetailItems <= 0 then
    _SP.Logger.LogWarn("[GachaUI] InitializeGachaList: %s: DetailItems not Valid! PoolID: %s", getDetailFunc, self.CurPoolID)
    return false
  end
  local IsCharacter = false
  local UPItemID = {}
  local PoolType = self.GachaUISystem:GetPoolType(self.CurPoolID)
  if PoolType == config.EPoolType.Character then
    IsCharacter = true
    if self.ViewType == self.ParentSubModule.SubModuleConfig.EPopType.Up and ("SSR" == rarity or "SR" == rarity) then
      local Characters = self.GachaUISystem[getCharactersFunc](self.GachaUISystem, self.CurPoolID)
      if Characters then
        for _, CharacterID in pairs(Characters) do
          local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
          if C_CharacterClientTableRow and C_CharacterClientTableRow.ItemID then
            table.insert(UPItemID, C_CharacterClientTableRow.ItemID)
          end
        end
      else
        _SP.Logger.LogWarn("[GachaUI] InitializeGachaList: " .. rarity .. "Characters not Valid! PoolID: %s", self.CurPoolID)
      end
    end
  elseif PoolType == config.EPoolType.Motive then
    if self.ViewType == self.ParentSubModule.SubModuleConfig.EPopType.Up and ("SSR" == rarity or "SR" == rarity) then
      local Motives = self.GachaUISystem[getMotivesFunc](self.GachaUISystem, self.CurPoolID)
      if Motives then
        UPItemID = Motives
      else
        _SP.Logger.LogWarn("[GachaUI] InitializeGachaList: " .. rarity .. "Motives not Valid! PoolID: %s", self.CurPoolID)
      end
    end
  else
    _SP.Logger.LogWarn("[GachaUI] InitializeGachaList: PoolType not Valid! PoolID: %s", self.CurPoolID)
    return false
  end
  local handleKey = rarity .. "ListHandle"
  if self[handleKey] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self[handleKey])
    self[handleKey] = nil
  end
  self[handleKey] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(widget.BP_OnEntryInitialized, self, self.OnEntryItemListInitialized, DetailItems, UPItemID, IsCharacter)
  widget:BP_SetListItems(#DetailItems)
  return true
end

function c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if self.ViewType == self.ParentSubModule.SubModuleConfig.EPopType.Normal or 2 == self.CurPage then
    if Widget then
      local Text = ""
      local LocID
      if 1 == Index then
        LocID = self.ParentSubModule.SubModuleConfig.LocID.DetailSubTitle
      elseif 2 == Index then
        LocID = self.GachaUISystem:GetDetailTitleID(self.CurPoolID)
      elseif 3 == Index then
        LocID = self.GachaUISystem:GetDetailDescID(self.CurPoolID)
      elseif 4 == Index then
        LocID = self.GachaUISystem:GetSecondDetailTitleID(self.CurPoolID)
      elseif 5 == Index then
        LocID = self.GachaUISystem:GetSecondDetailDescID(self.CurPoolID)
      elseif 6 == Index then
        LocID = self.GachaUISystem:GetSSRRateID(self.CurPoolID)
      elseif 7 == Index then
        LocID = self.GachaUISystem:GetSSRRateDescID(self.CurPoolID)
      elseif 8 == Index then
        InitializeGachaList(self, "SSR", Widget.Unifallview_GridList, self.ParentSubModule.SubModuleConfig)
      elseif 9 == Index then
        LocID = self.GachaUISystem:GetSRRateID(self.CurPoolID)
      elseif 10 == Index then
        LocID = self.GachaUISystem:GetSRRateDescID(self.CurPoolID)
      elseif 11 == Index then
        InitializeGachaList(self, "SR", Widget.Unifallview_GridList, self.ParentSubModule.SubModuleConfig)
      elseif 12 == Index then
        LocID = self.GachaUISystem:GetRRateID(self.CurPoolID)
      elseif 13 == Index then
        LocID = self.GachaUISystem:GetRRateDescID(self.CurPoolID)
      elseif 14 == Index then
        InitializeGachaList(self, "R", Widget.Unifallview_GridList, self.ParentSubModule.SubModuleConfig)
      end
      if LocID then
        Text = _SP.MultiLanguageManager:GetLanguageTransData(LocID) or "EmptyText"
        if Widget.RichText_Title then
          Widget.RichText_Title:SetText(Text)
        end
        if Widget.RichText_Content then
          Widget.RichText_Content:SetText(Text)
        end
      end
    end
  elseif Widget then
    local Text = ""
    local LocID
    if 1 == Index then
      LocID = self.ParentSubModule.SubModuleConfig.LocID.UpSubTitle
    elseif 2 == Index then
      LocID = self.GachaUISystem:GetSSRRateID(self.CurPoolID)
    elseif 3 == Index then
      local PoolType = self.GachaUISystem:GetPoolType(self.CurPoolID)
      if PoolType then
        if PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Character then
          local SSRCharacters = self.GachaUISystem:GetSSRCharacters(self.CurPoolID)
          if SSRCharacters then
            if self.SSRCharactersListHandle then
              _SP.DelegateEntry:UnRegisterCppDelegate(self.SSRCharactersListHandle)
              self.SSRCharactersListHandle = nil
            end
            self.SSRCharactersListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.Unifallview_GridList.BP_OnEntryInitialized, self, self.OnEntryCharactersInitialized, SSRCharacters, true)
            Widget.Unifallview_GridList:BP_SetListItems(#SSRCharacters)
          else
            _SP.Logger.LogWarn("[GachaUI] c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized SSRCharacters not Valid! PoolID: %s", self.CurPoolID)
          end
        elseif PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Motive then
          local SSRMotives = self.GachaUISystem:GetSSRMotives(self.CurPoolID)
          if SSRMotives then
            if self.SSRMotivesListHandle then
              _SP.DelegateEntry:UnRegisterCppDelegate(self.SSRMotivesListHandle)
              self.SSRMotivesListHandle = nil
            end
            self.SSRMotivesListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.Unifallview_GridList.BP_OnEntryInitialized, self, self.OnEntryMotivesInitialized, SSRMotives, true)
            Widget.Unifallview_GridList:BP_SetListItems(#SSRMotives)
          else
            _SP.Logger.LogWarn("[GachaUI] c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized SSRMotives not Valid! PoolID: %s", self.CurPoolID)
          end
        end
      else
        _SP.Logger.LogWarn("[GachaUI] c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized PoolType not Valid! PoolID: %s", self.CurPoolID)
      end
    elseif 4 == Index then
      LocID = self.GachaUISystem:GetSRRateID(self.CurPoolID)
    elseif 5 == Index then
      local PoolType = self.GachaUISystem:GetPoolType(self.CurPoolID)
      if PoolType then
        if PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Character then
          local SRCharacters = self.GachaUISystem:GetSRCharacters(self.CurPoolID)
          if SRCharacters then
            if self.SRCharactersListHandle then
              _SP.DelegateEntry:UnRegisterCppDelegate(self.SRCharactersListHandle)
              self.SRCharactersListHandle = nil
            end
            self.SRCharactersListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.Unifallview_GridList.BP_OnEntryInitialized, self, self.OnEntryCharactersInitialized, SRCharacters, false)
            Widget.Unifallview_GridList:BP_SetListItems(#SRCharacters)
          else
            _SP.Logger.LogWarn("[GachaUI] c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized SRCharacters not Valid! PoolID: %s", self.CurPoolID)
          end
        elseif PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Motive then
          local SRMotives = self.GachaUISystem:GetSRMotives(self.CurPoolID)
          if SRMotives then
            if self.SRMotivesListHandle then
              _SP.DelegateEntry:UnRegisterCppDelegate(self.SRMotivesListHandle)
              self.SRMotivesListHandle = nil
            end
            self.SRMotivesListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.Unifallview_GridList.BP_OnEntryInitialized, self, self.OnEntryMotivesInitialized, SRMotives, false)
            Widget.Unifallview_GridList:BP_SetListItems(#SRMotives)
          else
            _SP.Logger.LogWarn("[GachaUI] c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized SRMotives not Valid! PoolID: %s", self.CurPoolID)
          end
        end
      else
        _SP.Logger.LogWarn("[GachaUI] c_UMG_GachaUI_PoolDetail_Popup:OnEntryButtonInitialized PoolType not Valid! PoolID: %s", self.CurPoolID)
      end
    end
    if LocID then
      Text = _SP.MultiLanguageManager:GetLanguageTransData(LocID) or "EmptyText"
      if Widget.RichText_Title then
        Widget.RichText_Title:SetText(Text)
      end
      if Widget.RichText_Content then
        Widget.RichText_Content:SetText(Text)
      end
    end
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:OnEntryCharactersInitialized(DelegateID, Index, Widget, Characters, IsSSR)
  Index = Index + 1
  if Widget then
    local CharacterID = Characters[Index]
    if CharacterID then
      if IsSSR then
        Widget.Switcher_Quality:SetActiveWidgetIndex(0)
      else
        Widget.Switcher_Quality:SetActiveWidgetIndex(1)
      end
      Widget.Switcher_Character:SetActiveWidgetIndex(0)
      Widget.Img_Portrait:SetVisibility(UE.ESlateVisibility.Collapsed)
      local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
      local card_icon_path = nil ~= player_detail_data and player_detail_data:GetCharacterCardIconFromTable(CharacterID) or nil
      if card_icon_path then
        self.IconLoader:LoadIcon(card_icon_path, self, self.SetTextureAsset, Widget.Img_Portrait)
      end
      Widget.Stars_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Stars_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Stars_3:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Stars_4:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if IsSSR then
        Widget.Stars_5:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Stars_5:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      Widget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
      local P_CharacterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
      if P_CharacterTableRow then
        local C_CharacterElementTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, tonumber(P_CharacterTableRow.Element_Type))
        if C_CharacterElementTableRow and C_CharacterElementTableRow.ElementIconColor then
          self.IconLoader:LoadIcon(C_CharacterElementTableRow.ElementIconColor, self, self.SetTextureAsset, Widget.Img_Attribute)
        end
      end
      local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
      if C_CharacterClientTableRow then
        if self.ParentSubModule.SubModuleConfig.ShowTitleChrIDs and self.ParentSubModule.SubModuleConfig.ShowTitleChrIDs[CharacterID] then
          if C_CharacterClientTableRow.Title then
            Widget.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(C_CharacterClientTableRow.Title))
          end
        elseif C_CharacterClientTableRow.Name then
          Widget.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(C_CharacterClientTableRow.Name))
        end
      else
        _SP.Logger.LogError("c_UMG_GachaUI_PoolDetail_Popup:OnEntryCharactersInitialized c_UMG_GachaUI_PoolDetail_Popup:OnEntryCharactersInitialized C_CharacterClientTableRow is nil pls check")
      end
      Widget.Img_CharacterTypeIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      if P_CharacterTableRow then
        local C_IdentityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, P_CharacterTableRow.Identity_Type)
        if C_IdentityTableRow and C_IdentityTableRow.IconPath then
          self.IconLoader:LoadIcon(C_IdentityTableRow.IconPath, self, self.SetTextureAsset, Widget.Img_CharacterTypeIcon)
        end
      end
    end
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:OnEntryMotivesInitialized(DelegateID, Index, Widget, Motives, IsSSR)
  Index = Index + 1
  if Widget then
    local MotiveID = Motives[Index]
    if MotiveID then
      if IsSSR then
        Widget.Switcher_Quality:SetActiveWidgetIndex(0)
      else
        Widget.Switcher_Quality:SetActiveWidgetIndex(1)
      end
      Widget.Switcher_Character:SetActiveWidgetIndex(1)
      Widget.Img_Wapon:SetVisibility(UE.ESlateVisibility.Collapsed)
      local C_MotiveTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveTable, MotiveID)
      local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
      local motive_icon_path = nil ~= player_detail_data and player_detail_data:GetMotiveIconPathByTableID(MotiveID) or ""
      if "" ~= motive_icon_path then
        self.IconLoader:LoadIcon(motive_icon_path, self, self.SetTextureAsset, Widget.Img_Wapon)
      end
      Widget.Stars_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Stars_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Stars_3:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Stars_4:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if IsSSR then
        Widget.Stars_5:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Stars_5:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      Widget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_CharacterTypeIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      local P_MotiveTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, MotiveID)
      if P_MotiveTableRow then
        local C_IdentityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, P_MotiveTableRow.Identity)
        if C_IdentityTableRow and C_IdentityTableRow.IconPath then
          self.IconLoader:LoadIcon(C_IdentityTableRow.IconPath, self, self.SetTextureAsset, Widget.Img_CharacterTypeIcon)
        end
      end
      local motive_name = nil ~= player_detail_data and player_detail_data:GetMotiveNameByTableID(MotiveID) or -1
      if -1 ~= motive_name then
        Widget.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motive_name))
      end
    end
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:OnEntryItemListInitialized(DelegateID, Index, Widget, DetailItems, UPItemID, IsCharacter)
  Index = Index + 1
  if Widget and DetailItems and DetailItems[Index] then
    local ItemUIID = DetailItems[Index]
    if IsCharacter then
      local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
      local C_ItemUITableRow = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(ItemUIID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemUIID)
      if C_ItemUITableRow then
        if self.ParentSubModule.SubModuleConfig.ShowTitleItemUIIDs and self.ParentSubModule.SubModuleConfig.ShowTitleItemUIIDs[ItemUIID] then
          local CharacterID = self.ParentSubModule.SubModuleConfig.ShowTitleItemUIIDs[ItemUIID]
          local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
          if C_CharacterClientTableRow and C_CharacterClientTableRow.Title then
            Widget.RichText_GridCellText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(C_CharacterClientTableRow.Title))
          end
        elseif C_ItemUITableRow.Name then
          Widget.RichText_GridCellText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(C_ItemUITableRow.Name))
        end
      else
        _SP.Logger.LogError("c_UMG_GachaUI_PoolDetail_Popup:OnEntryItemListInitialized C_ItemUITableRow is nil pls check ItemUIID:%s", tostring(ItemUIID))
        return
      end
    else
      local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
      local motive_name = nil ~= player_detail_data and player_detail_data:GetMotiveNameByTableID(DetailItems[Index]) or -1
      if -1 ~= motive_name then
        Widget.RichText_GridCellText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motive_name))
      end
    end
    if _SP.SPUtil.TableContains(UPItemID, DetailItems[Index]) then
      Widget.Img_UpTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_UpTag:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, true)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_GachaUI_PoolDetail_Popup:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
  else
  end
end

function c_UMG_GachaUI_PoolDetail_Popup:BindEvent_UMG_Popup_Top_Left_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_GachaUI_PoolDetail_Popup")
end

function c_UMG_GachaUI_PoolDetail_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.bExitFromKey = true
    self:BindEvent_UMG_Popup_Top_Left_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    return true
  end
  return false
end

return c_UMG_GachaUI_PoolDetail_Popup
