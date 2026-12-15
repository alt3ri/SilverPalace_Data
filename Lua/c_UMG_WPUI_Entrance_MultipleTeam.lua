local c_UMG_WPUI_Entrance_MultipleTeam = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_MultipleTeam:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tips_Text_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleIcon_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleIcon_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleIcon_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleIcon_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_ElementEntrance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WrapBox_Role_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_RecommendTeam_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_RoleDetail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Team_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_RoleDetail_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_RoleIcon_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Start_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Stop_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Cell_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.WantedPosterEntranceUISystem
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterEntranceTeamSystem
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_MultipleTeam : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_MultipleTeam : CharacterDataSystem is nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.WPSettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  self.EntranceMainController = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_Entrance_Main")
  self:InitButtonsEvent()
end

function c_UMG_WPUI_Entrance_MultipleTeam:InitButtonsEvent()
  local characterCount = 4
  for i = 1, characterCount do
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnClicked"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s_Btn_ClickArea_OnClicked!!!", i)
      self:OnClickedCharacterSlot(i)
    end
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnPressed"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s_Btn_ClickArea_OnPressed!!!", i)
      self:OnPressedCharacterSlot(i)
    end
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnHovered"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s_Btn_ClickArea_OnHovered!!!", i)
      self:OnHoveredCharacterSlot(i)
    end
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnUnhovered"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s_Btn_ClickArea_OnUnhovered!!!", i)
      self:OnUnhoveredCharacterSlot(i)
    end
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnShow()
  self.RefreshTeamHandle = self.TeamSystem.OnEventRefreshTeam:Register(self, self.OnRefreshTeam)
  self:BindDynamicController()
  self:InitStaticTrans()
  self:OnRefreshTeam()
  self:ShowBySwitchShowInfo()
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Team_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_RoleDetail_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_RoleIcon_WBPText", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("Btn_Stop_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Continue_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Start_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Element_Cell_UMG_InputPrompt_WBPText", 1000001009)
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnHidden()
  self:UnBindDynamicController()
  if self.BindTeamBtnClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTeamBtnClicked)
    self.BindTeamBtnClicked = nil
  end
  self.TeamSystem.OnEventRefreshTeam:UnRegister(self.RefreshTeamHandle)
end

function c_UMG_WPUI_Entrance_MultipleTeam:BindDynamicController()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.ElementEntranceController = PlatformUIModule:GetWidgetController("WantedPoster_ElementEntrance", self.WidgetBP.Element_Cell, self.TeamSystem)
end

function c_UMG_WPUI_Entrance_MultipleTeam:UnBindDynamicController()
  if self.ElementEntranceController then
    self.ElementEntranceController:Release()
    self.ElementEntranceController = nil
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:BindEvent_UMG_WPUI_HilbertRecommendTeam_171_Button_Team_OnClicked()
  self.TeamSystem:SaveTeamData(function()
    local CurSelectedLevelID = self.TeamSystem:GetCurSelectLevelId()
    local ActiveParams = {LevelId = CurSelectedLevelID}
    _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterTeamRecommendUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "WantedPosterTeamRecommendUI", ActiveParams, false)
  end)
end

function c_UMG_WPUI_Entrance_MultipleTeam:UpdateTeamRecommendBtnShow()
  self:SetWidgetLuaBindingValue("Slot_RecommendTeam_Visibility", UE.ESlateVisibility.Hidden)
  if not self.UISystem:GetCurLevelUnlock() then
    return
  end
  if self.UISystem and self.UISystem.bSnapShot then
    return
  end
  local CurSelectedLevelID = self.TeamSystem:GetCurSelectLevelId()
  local CurSelectedLevelEntry = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, CurSelectedLevelID)
  if not CurSelectedLevelEntry then
    return
  end
  if not CurSelectedLevelEntry.TeamRecommendGroup or CurSelectedLevelEntry.TeamRecommendGroup <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("Slot_RecommendTeam_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WPUI_Entrance_MultipleTeam:ShowBySwitchShowInfo()
  if self.UISystem.hasSwitchShowInfo and self.UISystem.LogicLayer > 2 then
    self.UISystem.LogicLayer = self.UISystem.LogicLayer - 1
    self:ShowCharacterListPanel()
  elseif self.UISystem.hasSwitchShowInfo then
    self.UISystem.hasSwitchShowInfo = false
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:InitStaticTrans()
  self.WidgetBP.Btn_Start:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000214))
  self.WidgetBP.Btn_Stop:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000218))
  self.WidgetBP.Btn_Continue:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000217))
  self.WidgetBP.UMG_WPUI_HilbertRecommendTeam_171.RichText_Team:SetText((_SP.MultiLanguageManager:GetLanguageTransData(1910000281)))
  local needAssistCount = self.UISystem:GetCurAreaAssistCount()
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Text_Limited_Text", 1910000216, nil, needAssistCount)
  self:SetWidgetLuaBindingLocalizedText("TeamTitle_Text", 1910000214)
  self.WidgetBP.RoleIcon_1.Text_Hint:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000311))
  self.WidgetBP.RoleIcon_1.Panel_Hint:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.RoleIcon_1.Panel_Add:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.RoleIcon_1.Img_Circle:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnRefreshTeam()
  local teamInfos = self.TeamSystem.TeamInfos
  for slot = 1, 4 do
    local roleID = teamInfos[slot]
    local headItem = self.WidgetBP["RoleIcon_" .. slot]
    headItem.Img_Slc:SetVisibility(UE.ESlateVisibility.Collapsed)
    if roleID and 0 ~= roleID then
      headItem.Wgs_Add:SetActiveWidgetIndex(1)
      local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(roleID)
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(roleBaseInfo.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, headItem.Img_Avatar, "BaseTexture")
      end
      local RareType = roleBaseInfo.Rare_Type
      if RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
        headItem.WidgetSwitcher_Quality:SetActiveWidgetIndex(0)
      elseif RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
        headItem.WidgetSwitcher_Quality:SetActiveWidgetIndex(1)
      end
    else
      headItem.Wgs_Add:SetActiveWidgetIndex(0)
    end
  end
  self:ShowSelectedSlot(3 == self.UISystem.LogicLayer)
  self:SetButtonState()
  self:UpdateTeamRecommendBtnShow()
  if self.UISystem:GetCurLevelUnlock() then
    self:SetWidgetLuaBindingValue("WrapBox_Role_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("TeamTitle_Visibility", 2 == self.UISystem.LogicLayer and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("WrapBox_Role_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TeamTitle_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.ElementEntranceController:OnTeamDataChanged(teamInfos)
end

function c_UMG_WPUI_Entrance_MultipleTeam:ShowSelectedSlot(bShow)
  if bShow then
    if self.TeamSystem.hasNextSlot then
      self.WidgetBP["RoleIcon_" .. self.TeamSystem.NextSlot].Img_Slc:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif self.TeamSystem.hasNextSlot then
    self.WidgetBP["RoleIcon_" .. self.TeamSystem.NextSlot].Img_Slc:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:ShowCharacterListPanel()
  self.UISystem:ShowCharacterList()
  self:ShowSelectedSlot(true)
  self:SetWidgetLuaBindingValue("Slot_ElementEntrance_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Img_Bg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_RoleDetail_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("TeamTitle_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetButtonState()
end

function c_UMG_WPUI_Entrance_MultipleTeam:HiddenCharacterListPanel()
  self.UISystem:HiddenCharacterList()
  self:ShowSelectedSlot(false)
  self:SetWidgetLuaBindingValue("Slot_ElementEntrance_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_Bg_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_RoleDetail_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("TeamTitle_Visibility", 2 == self.UISystem.LogicLayer and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetButtonState()
end

function c_UMG_WPUI_Entrance_MultipleTeam:CallBack_CharacterDetail()
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_MultipleTeam:CallBack_CharacterDetail excute!!!")
  self.UISystem:JumpToCharacterShow()
end

function c_UMG_WPUI_Entrance_MultipleTeam:BindEvent_Btn_RoleDetail_ButtonClickedEvent()
  if not self.UISystem:GetCurLevelUnlock() then
    return
  end
  if 3 == self.UISystem.LogicLayer then
    if self.TeamSystem.WaitTeamData then
      return
    end
    self.TeamSystem:SaveTeamData(function()
      self:CallBack_CharacterDetail()
    end)
  elseif 2 == self.UISystem.LogicLayer then
    self.UISystem:JumpToCharacterShow()
  elseif 1 == self.UISystem.LogicLayer then
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:CallBack_IntoLevel()
  self.UISystem:ReqEnterWantedPoster()
end

function c_UMG_WPUI_Entrance_MultipleTeam:BindEvent_Btn_Start_ButtonClickedEvent()
  if 3 == self.UISystem.LogicLayer then
    if self.TeamSystem.WaitTeamData then
      return
    end
    if self.TeamSystem:IsTeamInRule() then
      self.TeamSystem:SaveTeamData(function()
        self:CallBack_IntoLevel()
      end)
    end
  elseif 2 == self.UISystem.LogicLayer then
    if self.TeamSystem:IsTeamInRule() then
      self.UISystem:ReqEnterWantedPoster()
    else
      self:ShowCharacterListPanel()
    end
  elseif 1 == self.UISystem.LogicLayer then
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:BindEvent_Btn_Stop_ButtonClickedEvent()
  self.UISystem:ReqStopWantedPoster()
end

function c_UMG_WPUI_Entrance_MultipleTeam:BindEvent_Btn_Continue_ButtonClickedEvent()
  self.UISystem:ReqEnterWantedPoster()
end

function c_UMG_WPUI_Entrance_MultipleTeam:SetButtonState()
  if not self.UISystem.bSnapShot then
    self:SetWidgetLuaBindingValue("HorizontalBox_Confirm_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if 3 == self.UISystem.LogicLayer then
      if self.TeamSystem:IsTeamInRule() then
        self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_ActiveWidgetIndex", 0)
      else
        self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_ActiveWidgetIndex", 1)
        local needAssistCount = self.UISystem:GetCurAreaAssistCount()
        self:SetWidgetLuaBindingLocalizedText("Tips_Text_Text_Limited_Text", 1910000216, nil, needAssistCount)
      end
      self.WidgetBP.Btn_Start:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000215))
    elseif self.UISystem:GetCurLevelUnlock() then
      self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_ActiveWidgetIndex", 0)
      if self.TeamSystem:IsTeamInRule() then
        self.WidgetBP.Btn_Start:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000215))
      else
        self.WidgetBP.Btn_Start:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000214))
      end
    else
      self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_ActiveWidgetIndex", 1)
      local unlock_desc, unlock_params = self.UISystem:GetCurLevelUnlockInfo()
      if type(unlock_params) == "table" and #unlock_params > 0 then
        self:SetWidgetLuaBindingLocalizedText("Tips_Text_Text_Limited_Text", unlock_desc, nil, table.unpack(unlock_params))
      else
        self:SetWidgetLuaBindingLocalizedText("Tips_Text_Text_Limited_Text", unlock_desc)
      end
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_Confirm_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_Visibility", UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  if not ImgWidgetM then
    return
  end
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnClickedCharacterSlot(slot)
  if not self.UISystem:GetCurLevelUnlock() then
    return
  end
  if 3 == self.UISystem.LogicLayer then
  elseif 2 == self.UISystem.LogicLayer then
    if not self.UISystem:HandleSnapShotCharacter() then
      self:ShowCharacterListPanel()
    end
  elseif 1 == self.UISystem.LogicLayer then
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnPressedCharacterSlot(slotIndex)
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_MultipleTeam:OnPressedCharacterSlot slotIndex:%s", slotIndex)
  if not self.EntranceMainController then
    return
  end
  if not self.TeamSystem or not self.TeamSystem.TeamInfos then
    return
  end
  if self.UISystem and self.UISystem.bSnapShot then
    return
  end
  local RoleID = self.TeamSystem.TeamInfos[slotIndex]
  if not RoleID then
    return
  end
  self.EntranceMainController:OnPressedDragWidget(RoleID, UE.EDragDirection.All)
  self.UISystem:DragFromCharacterList(RoleID, slotIndex)
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnHoveredCharacterSlot(slotIndex)
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_MultipleTeam:OnHoveredCharacterSlot  slotIndex:%s", slotIndex)
  local Widget = self.WidgetBP[table.concat({"RoleIcon_", slotIndex})]
  if Widget and self.UISystem:IsInDragMode() then
    self.UISystem:DragToCharacterList(slotIndex)
  end
end

function c_UMG_WPUI_Entrance_MultipleTeam:OnUnhoveredCharacterSlot(slotIndex)
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_MultipleTeam:OnUnHoveredCharacterSlot ,slotIndex:%s", slotIndex)
  local Widget = self.WidgetBP[table.concat({"RoleIcon_", slotIndex})]
  if Widget and self.UISystem:IsInDragMode() then
    self.UISystem:ClearDragTo()
  end
end

return c_UMG_WPUI_Entrance_MultipleTeam
