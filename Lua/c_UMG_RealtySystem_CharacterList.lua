local c_UMG_RealtySystem_CharacterList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_CharacterList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Slot_Patrol_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_Text_Choose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_Btn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Patrol_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_Stationed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Text_Choose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_NotStationed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_Profit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_ProfitFigure_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_UMG_RealtySystem_AvatarBtn_Badge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_Finished_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RealtySystem_Details_Patrol_Btn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Patrol_Btn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolReward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolReward_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnInitialize PlayerDetailDataModule is nil")
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnInitialize PopupModule is nil!")
    return
  end
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnInitialize HouseModule is nil!")
    return
  end
  self.RealtyPatrol = self:GetSubModuleSystem("RealtyPatrol")
  if not self.RealtyPatrol then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnInitialize RealtyPatrol is nil!")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabRoleClickBind = {}
  self.TabRoleInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnRoleTabEntryInitialized)
  self.TabRoleReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnRoleTabEntryReleased)
  self.TabRoleFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnListInitFinished, self, self.OnRoleTabEntryFinished)
  self.TabAttrHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView.BP_OnEntryInitialized, self, self.OnAttrEntryInitialized)
  self.TabAttrReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView.BP_OnEntryReleased, self, self.OnAttrEntryReleased)
  self.TabTeamHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView_Team.BP_OnEntryInitialized, self, self.OnTeamEntryInitialized)
  self.TabTeamReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView_Team.BP_OnEntryReleased, self, self.OnTeamEntryReleased)
  self.TabRewardHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolReward.UniFallView.BP_OnEntryInitialized, self, self.OnRewardEntryInitialized)
  self.TabRewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolReward.UniFallView.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  self.TabPatrolRewardClickBind = {}
  self.TabPatrolRewardClickBindGamepad = nil
  self.TeamClickBind = {}
  self.StationClickBind = {}
  self.PatrolUIDataList = {}
  self.PatrolTeamSelected = {}
  self.StationTeamSelected = {}
  self.SelectedPatrolRawardItemList = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_IntroductionTitle_Text_Introduction_Text", self.ParentSubModule.SubModuleConfig.LocID.CharacterList_Title)
  self:SetWidgetLuaBindingLocalizedText("Empty_TextBlock_NoItemTips_Text", self.ParentSubModule.SubModuleConfig.LocID.NoItemTips)
  self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Patrol_Btn_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.StartPatrol)
  self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Patrol_Btn_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolReward_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_Btn_Stationed_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_Btn_Remove_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_RealtySystem_CharacterList:OnUnInitialize()
  self.PlayerDetailDataModule = nil
  self.PopupModule = nil
  self.HouseModule = nil
  self.RealtyPatrol = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.TabRoleClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabRoleClickBind = nil
  if self.TabRoleInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleInitHandle)
    self.TabRoleInitHandle = nil
  end
  if self.TabRoleReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleReleasedHandle)
    self.TabRoleReleasedHandle = nil
  end
  if self.TabRoleFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleFinishedHandle)
    self.TabRoleFinishedHandle = nil
  end
  if self.TabAttrHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabAttrHandle)
    self.TabAttrHandle = nil
  end
  if self.TabAttrReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabAttrReleasedHandle)
    self.TabAttrReleasedHandle = nil
  end
  if self.TabTeamHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabTeamHandle)
    self.TabTeamHandle = nil
  end
  if self.TabTeamReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabTeamReleasedHandle)
    self.TabTeamReleasedHandle = nil
  end
  if self.TabRewardHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRewardHandle)
    self.TabRewardHandle = nil
  end
  if self.TabRewardReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRewardReleasedHandle)
    self.TabRewardReleasedHandle = nil
  end
  if self.TabPatrolRewardClickBind then
    for k, v in pairs(self.TabPatrolRewardClickBind) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.TabPatrolRewardClickBind = nil
  end
  if self.TabPatrolRewardClickBindGamepad then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabPatrolRewardClickBindGamepad)
    self.TabPatrolRewardClickBindGamepad = nil
  end
  for k, v in pairs(self.TeamClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TeamClickBind = nil
  for k, v in pairs(self.StationClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.StationClickBind = nil
  self.PatrolUIDataList = nil
  self.PatrolTeamSelected = nil
  self.StationTeamSelected = nil
  self.SelectedPatrolRawardItemList = nil
end

function c_UMG_RealtySystem_CharacterList:OnShow()
  self.HouseID = self.RealtyPatrol:GetHourseID()
  self.CharacterWorkType = self.RealtyPatrol:GetCharacterWorkType()
  self.PatrolUIDataList = self.RealtyPatrol:GetPatrolUIDataList()
  self.SlotNum = self.RealtyPatrol:GetSlotNum()
  _SP.Logger.LogTable("c_UMG_RealtySystem_CharacterList:OnShow : self.PatrolUIDataList", self.PatrolUIDataList)
  self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UMG_Common_Label.InputPrompt.Txt_Key:SetText("")
  if self.CharacterWorkType == self.ParentSubModule.SubModuleConfig.ECharacterWorkType.Patrol then
    self.WidgetBinding.Slot_Patrol_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Slot_Stationed_Visibility = UE.ESlateVisibility.Collapsed
    local count = #self.PatrolUIDataList
    if count < 0 then
      self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBP.UniFallView:ScrollToTop()
      self.WidgetBP.UniFallView:BP_SetListItems(count)
    end
    self.DispatchTime = self.RealtyPatrol:GetDispatchTime()
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Patrol_Text_Choose_Text", self.ParentSubModule.SubModuleConfig.LocID.ChoosePatrolTitle)
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_UMG_Common_Label_Text_Title_Text", self.ParentSubModule.SubModuleConfig.LocID.PatrolTeamTitle)
    self.ElementRequirementList = self.RealtyPatrol:GetElementRequirementList()
    self.IdentityRequirementList = self.RealtyPatrol:GetIdentityRequirementList()
    local count = #self.ElementRequirementList + #self.IdentityRequirementList
    if count > 0 then
      self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView:BP_SetListItems(count)
    end
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolReward_Text_Title_Text", self.ParentSubModule.SubModuleConfig.LocID.PatrolRewardTitle)
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity = 1
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_Finished_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_ProgressBar_Percent = 0
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Btn_Click_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.Text_CD:SetText(self:GetTimeStr(self.DispatchTime))
    self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView_Team:BP_SetListItems(self.SlotNum)
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_bDisable = true
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_Btn_ClickArea_bIsEnabled = false
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_Visibility = UE.ESlateVisibility.HitTestInvisible
    self.PatrolRawardItemList = self.RealtyPatrol:GetPatrolRawardItemList()
    local RewardCount = #self.PatrolRawardItemList
    if RewardCount > 0 then
      self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolReward.UniFallView:BP_SetListItems(RewardCount)
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  elseif self.CharacterWorkType == self.ParentSubModule.SubModuleConfig.ECharacterWorkType.Stationed then
    self.WidgetBinding.Slot_Patrol_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Slot_Stationed_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local count = #self.PatrolUIDataList
    if count < 0 then
      self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBP.UniFallView:BP_SetListItems(count)
    end
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_Text_Choose_Text", self.ParentSubModule.SubModuleConfig.LocID.ChoosEStationTitle)
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_UMG_Common_Label_Text_Title_Text", self.ParentSubModule.SubModuleConfig.LocID.StationTitle)
    if self.StationClickBind[1] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.StationClickBind[1])
      self.StationClickBind[1] = nil
    end
    self.StationClickBind[1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_RealtySystem_Details_Stationed.UMG_RS_StationedTeam.UMG_RealtySystem_AvatarBtn.Btn_Click.OnClicked, self, self.OnStationClick, 1)
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_UMG_RealtySystem_AvatarBtn_Badge_Visibility = UE.ESlateVisibility.Collapsed
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnShow CharacterWorkType Error! CharacterWorkType: %s", self.CharacterWorkType)
  end
end

function c_UMG_RealtySystem_CharacterList:OnHidden()
  self.PatrolUIDataList = nil
  self.PatrolTeamSelected = {}
  self.StationTeamSelected = {}
  self.SelectedPatrolRawardItemList = {}
  if self.DispatchChangedID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.DispatchChangedID)
    self.DispatchChangedID = nil
  end
  self:TryReopenPatrolOverviewOnClose()
end

function c_UMG_RealtySystem_CharacterList:GetTimeStr(Seconds)
  Seconds = tonumber(Seconds) or 0
  Seconds = math.max(Seconds, 0)
  local OneDayTime = 86400
  local OneHourTime = 3600
  local OneMinTime = 60
  local Days = math.floor(Seconds / OneDayTime)
  local RemainingSeconds = Seconds % OneDayTime
  local Hours = math.floor(RemainingSeconds / OneHourTime)
  RemainingSeconds = RemainingSeconds % OneHourTime
  local Minutes = math.floor(RemainingSeconds / OneMinTime)
  local Seconds = RemainingSeconds % OneMinTime
  local TimeStr = ""
  TimeStr = string.format("<Time h=%d m=%d s=%d></Time>", Hours, Minutes, Seconds)
  TimeStr = _SP.RichTextUtil.TryRichTextConversation(TimeStr)
  return TimeStr
end

function c_UMG_RealtySystem_CharacterList:GetElementIconColor(CharacterElement_Type)
  local ElementIconColor
  local C_CharacterElementTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterElement_Type)
  if C_CharacterElementTableRow then
    if C_CharacterElementTableRow.ElementIconColor then
      ElementIconColor = C_CharacterElementTableRow.ElementIconColor
    else
      _SP.Logger.LogCfgError("C_CharacterElementTable", CharacterElement_Type, "ElementIconColor", "c_UMG_RealtySystem_CharacterList:GetElementIconColor: C_CharacterElementTableRow is nil! CharacterElement_Type:%s", CharacterElement_Type)
    end
  else
    _SP.Logger.LogCfgError("C_CharacterElementTable", CharacterElement_Type, nil, "c_UMG_RealtySystem_CharacterList:GetElementIconColor: C_CharacterElementTableRow.ElementIconColor is nil! CharacterElement_Type:%s", CharacterElement_Type)
  end
  return ElementIconColor
end

function c_UMG_RealtySystem_CharacterList:GetIdentity_IconPath(CharacterIdentity_Type)
  local Identity_IconPath
  local C_IdentityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterIdentity_Type)
  if C_IdentityTableRow then
    if C_IdentityTableRow.IconPath then
      Identity_IconPath = C_IdentityTableRow.IconPath
    else
      _SP.Logger.LogCfgError("C_IdentityTable", CharacterIdentity_Type, "IconPath", "c_UMG_RealtySystem_CharacterList:GetIdentity_IconPath: C_IdentityTableRow is nil! CharacterIdentity_Type:%s", CharacterIdentity_Type)
    end
  else
    _SP.Logger.LogCfgError("C_IdentityTable", CharacterIdentity_Type, nil, "c_UMG_RealtySystem_CharacterList:GetIdentity_IconPath: C_IdentityTableRow.CharacterIdentity_Type is nil! CharacterIdentity_Type:%s", CharacterIdentity_Type)
  end
  return Identity_IconPath
end

function c_UMG_RealtySystem_CharacterList:GetHouseName(HouseID)
  local HouseName
  local C_HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  if C_HouseTableRow then
    if C_HouseTableRow.RealEstateName then
      HouseName = C_HouseTableRow.RealEstateName
    else
      _SP.Logger.LogCfgError("C_HouseTable", HouseID, "RealEstateName", "c_UMG_RealtySystem_CharacterList:GetHouseName: C_HouseTableRow.RealEstateName is nil! HouseID:%s", HouseID)
    end
  else
    _SP.Logger.LogCfgError("C_HouseTable", HouseID, nil, "c_UMG_RealtySystem_CharacterList:GetHouseName: C_HouseTableRow.HouseID is nil! HouseID:%s", HouseID)
  end
  return HouseName
end

function c_UMG_RealtySystem_CharacterList:GetAttr_IconPath(AttrID)
  local Attr_IconPath
  local C_HousePropertyIconTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HousePropertyIconTable, AttrID)
  if C_HousePropertyIconTableRow then
    if C_HousePropertyIconTableRow.IconPath then
      Attr_IconPath = C_HousePropertyIconTableRow.IconPath
    else
      _SP.Logger.LogCfgError("C_HousePropertyIconTable", AttrID, "IconPath", "c_UMG_RealtySystem_CharacterList:GetAttr_IconPath: C_HousePropertyIconTableRow.IconPath is nil! AttrID:%s", AttrID)
    end
  else
    _SP.Logger.LogCfgError("C_HousePropertyIconTable", AttrID, nil, "c_UMG_RealtySystem_CharacterList:GetAttr_IconPath: C_HousePropertyIconTableRow.AttrID is nil! AttrID:%s", AttrID)
  end
  return Attr_IconPath
end

function c_UMG_RealtySystem_CharacterList:GetCharacterDisplayName(CharacterID, RichTextBlock)
  if not self.PlayerDetailDataModule then
    return "ErrorCharacterID"
  end
  if CharacterID == self.PlayerDetailDataModule:GetCurrentMainCharacterID() then
    local PlayerInfo = _SP.NetWork:GetPlayerInfo()
    if PlayerInfo and PlayerInfo.role_name and PlayerInfo.role_name ~= "" then
      return PlayerInfo.role_name
    end
  end
  local CharacterNameTransID = self.PlayerDetailDataModule:GetCharacterNameTransIDFromTable(CharacterID)
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(RichTextBlock, CharacterNameTransID)
  if bHasTranslated then
    return tostring(TransContent)
  end
  return self.PlayerDetailDataModule:GetCharacterName(CharacterID) or "ErrorCharacterID"
end

function c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized Widget is nil!")
    return
  end
  if not self.PatrolUIDataList[Index] then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized Index Error! Index: %s", Index)
    return
  end
  if self.TabRoleClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleClickBind[Index])
  end
  self.TabRoleClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClick, Index, self.PatrolUIDataList[Index].CharacterWorkState)
  local CharacterID = self.PatrolUIDataList[Index].CharacterID
  local ItemID = 0
  local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, self.PatrolUIDataList[Index].CharacterID)
  if C_CharacterClientTableRow then
    if C_CharacterClientTableRow.ItemID then
      ItemID = C_CharacterClientTableRow.ItemID
    else
      _SP.Logger.LogCfgError("C_CharacterClientTable", self.PatrolUIDataList[Index].CharacterID, "ItemID", "c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized: C_CharacterClientTableRow.ItemID is nil! CharacterID:%s", self.PatrolUIDataList[Index].CharacterID)
    end
  else
    _SP.Logger.LogCfgError("C_CharacterClientTable", self.PatrolUIDataList[Index].CharacterID, nil, "c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized: C_CharacterClientTableRow is nil! CharacterID:%s", self.PatrolUIDataList[Index].CharacterID)
  end
  local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.RoleItemLevel)
  local ContentText = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, self.PatrolUIDataList[Index].CharacterLevel)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.UMG_Common_Item_Large, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, ContentText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.RealtySystem, true)
  local FinalWidget = Widget.UMG_Common_Item_Large.Slot_CornerGroup:GetActiveChildWidget()
  if FinalWidget then
    FinalWidget.Img_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
    FinalWidget.Img_Identity:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Img_Attribute_IconPath = self:GetElementIconColor(self.PatrolUIDataList[Index].CharacterElement_Type)
    local Img_Identity_IconPath = self:GetIdentity_IconPath(self.PatrolUIDataList[Index].CharacterIdentity_Type)
    if Img_Attribute_IconPath then
      self.IconLoader:LoadIcon(Img_Attribute_IconPath, self, self.SetTextureAsset, FinalWidget.Img_Attribute)
    end
    if Img_Identity_IconPath then
      self.IconLoader:LoadIcon(Img_Identity_IconPath, self, self.SetTextureAsset, FinalWidget.Img_Identity)
    end
  else
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized: FinalWidget is nil!")
  end
  Widget.Text_Name:SetText(self:GetCharacterDisplayName(CharacterID, Widget.Text_Name))
  Widget.Text_Skill:SetText(self.PatrolUIDataList[Index].EffectTitle)
  Widget.SW_Effect:SetActiveWidgetIndex(0)
  Widget.Text_SkillEffect:SetText(self.PatrolUIDataList[Index].EffectDesc)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized: CharacterWorkState:%s", self.PatrolUIDataList[Index].CharacterWorkState)
  if self.PatrolUIDataList[Index].CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Free then
    Widget.Img_Patrolling:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.WidgetSwitcher:SetActiveWidgetIndex(3)
  elseif self.PatrolUIDataList[Index].CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Patrol then
    Widget.Img_Patrolling:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.WidgetSwitcher:SetActiveWidgetIndex(2)
    Widget.Text_Patrolling:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PatrollingState))
  elseif self.PatrolUIDataList[Index].CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Stationed then
    Widget.Img_Patrolling:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
    Widget.Text_Stationng:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.StationingState))
  elseif self.PatrolUIDataList[Index].CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.SelfStationed then
    Widget.Img_Patrolling:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.WidgetSwitcher:SetActiveWidgetIndex(1)
    Widget.Text_ShopEmployee:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.SelfStationState))
  else
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnRoleTabEntryInitialized: CharacterWorkState is invalid! CharacterWorkState: %s", self.PatrolUIDataList[Index].CharacterWorkState)
  end
  if self.CharacterWorkType == self.ParentSubModule.SubModuleConfig.ECharacterWorkType.Patrol then
    _SP.UIManager:SetNavigationContextId(Widget, 1, false)
    for i = 1, #self.PatrolUIDataList do
      local RoleWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
      if RoleWidget then
        if _SP.SPUtil.TableContains(self.PatrolTeamSelected, i) then
          local key
          for k, v in ipairs(self.PatrolTeamSelected) do
            if v == i then
              key = k
              break
            end
          end
          if key then
            RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            RoleWidget.Overlay:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            RoleWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            RoleWidget.Text_Registration:SetText(tostring(key))
          else
            _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange i is nil! i:%s", i)
          end
        else
          RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.Collapsed)
          RoleWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      else
        _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange RoleWidget is nil! i:%s", i)
      end
    end
  else
    _SP.UIManager:SetNavigationContextId(Widget, 2, false)
  end
end

function c_UMG_RealtySystem_CharacterList:OnRoleTabEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabRoleClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleClickBind[Index])
    self.TabRoleClickBind[Index] = nil
  end
end

function c_UMG_RealtySystem_CharacterList:OnRoleTabEntryFinished()
  if self.CharacterWorkType == self.ParentSubModule.SubModuleConfig.ECharacterWorkType.Patrol then
    self:TeamListChange()
  else
    if not self.StationTeamSelected[1] then
      for index, PatrolUIData in ipairs(self.PatrolUIDataList) do
        if PatrolUIData.CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.SelfStationed then
          self.StationTeamSelected[1] = index
          break
        end
      end
    end
    self:StationTeamListChange()
  end
end

function c_UMG_RealtySystem_CharacterList:TeamListChange()
  local ElementTypeSelected = {}
  local IdentitySelected = {}
  self.SelectedPatrolRawardItemList = {}
  for i = 1, self.SlotNum do
    local Widget = self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView_Team:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.Img_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
      local PatrolUIDataListIndex = self.PatrolTeamSelected[i]
      if PatrolUIDataListIndex then
        local PatrolUIData = self.PatrolUIDataList[PatrolUIDataListIndex]
        if not PatrolUIData then
          _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange PatrolUIData is nil! PatrolUIDataListIndex:%s", PatrolUIDataListIndex)
          return
        end
        if PatrolUIData.IsSatisfiedCondition and #PatrolUIData.PatrolRawardItemList > 0 then
          for i = 1, #PatrolUIData.PatrolRawardItemList do
            table.insert(self.SelectedPatrolRawardItemList, PatrolUIData.PatrolRawardItemList[i])
          end
        end
        Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
        Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Collapsed)
        local HeadIcon
        if self.PlayerDetailDataModule then
          HeadIcon = self.PlayerDetailDataModule:GetCharacterHeadIconFromTable(PatrolUIData.CharacterID)
        end
        if HeadIcon then
          self.IconLoader:LoadIcon(HeadIcon, self, self.SetTextureAsset, Widget.Icon_Avatar)
        end
        if not ElementTypeSelected[PatrolUIData.CharacterElement_Type] then
          ElementTypeSelected[PatrolUIData.CharacterElement_Type] = 1
        else
          ElementTypeSelected[PatrolUIData.CharacterElement_Type] = ElementTypeSelected[PatrolUIData.CharacterElement_Type] + 1
        end
        if not IdentitySelected[PatrolUIData.CharacterIdentity_Type] then
          IdentitySelected[PatrolUIData.CharacterIdentity_Type] = 1
        else
          IdentitySelected[PatrolUIData.CharacterIdentity_Type] = IdentitySelected[PatrolUIData.CharacterIdentity_Type] + 1
        end
      else
        Widget.WidgetSwitcher:SetActiveWidgetIndex(1)
        if i == #self.PatrolTeamSelected + 1 then
          Widget.Img_Highlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
      end
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange Widget is nil! i:%s", i)
    end
  end
  for i = 1, #self.PatrolUIDataList do
    local RoleWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if RoleWidget then
      if _SP.SPUtil.TableContains(self.PatrolTeamSelected, i) then
        local key
        for k, v in ipairs(self.PatrolTeamSelected) do
          if v == i then
            key = k
            break
          end
        end
        if key then
          RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          RoleWidget.Overlay:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          RoleWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          RoleWidget.Text_Registration:SetText(tostring(key))
        else
          _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange i is nil! i:%s", i)
        end
      else
        RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.Collapsed)
        RoleWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange RoleWidget is nil! i:%s", i)
    end
  end
  local IsSatisfiedCondition = true
  local RequirementListLength = #self.ElementRequirementList + #self.IdentityRequirementList
  if 0 == RequirementListLength then
    IsSatisfiedCondition = true
  else
    for Index = 1, RequirementListLength do
      local ElementWidget = self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolTeam.UniFallView:GetEntryWidgetFromItem(Index - 1)
      if ElementWidget then
        if not self.ElementRequirementList[Index] and not self.IdentityRequirementList[Index - #self.ElementRequirementList] then
          _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange Index Error! Index: %s", Index)
          return
        end
        if self.ElementRequirementList[Index] then
          local SelectedElementCount = ElementTypeSelected[self.ElementRequirementList[Index].ElementType]
          if SelectedElementCount and SelectedElementCount >= self.ElementRequirementList[Index].Count then
            ElementWidget.Text_Num:SetColorAndOpacity(ElementWidget.TextColor[1])
          else
            ElementWidget.Text_Num:SetColorAndOpacity(ElementWidget.TextColor[2])
            IsSatisfiedCondition = false
          end
        elseif self.IdentityRequirementList[Index - #self.ElementRequirementList] then
          local SelectedIdentityCount = IdentitySelected[self.IdentityRequirementList[Index - #self.ElementRequirementList].Identity]
          if SelectedIdentityCount and SelectedIdentityCount >= self.IdentityRequirementList[Index - #self.ElementRequirementList].Count then
            ElementWidget.Text_Num:SetColorAndOpacity(ElementWidget.TextColor[1])
          else
            ElementWidget.Text_Num:SetColorAndOpacity(ElementWidget.TextColor[2])
            IsSatisfiedCondition = false
          end
        end
      else
        _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:TeamListChange ElementWidget is nil! Index:%s", Index)
      end
    end
  end
  self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_Common_Function_Tip:SetVisibility(UE.ESlateVisibility.Collapsed)
  if IsSatisfiedCondition and #self.PatrolTeamSelected >= self.SlotNum then
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_bDisable = false
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_Btn_ClickArea_bIsEnabled = true
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_bDisable = true
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_Btn_ClickArea_bIsEnabled = false
    self.WidgetBinding.UMG_RealtySystem_Details_Patrol_Btn_Visibility = UE.ESlateVisibility.HitTestInvisible
    if #self.PatrolTeamSelected >= self.SlotNum then
      self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_Common_Function_Tip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_Common_Function_Tip.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100251))
    end
  end
  local RewardCount = #self.PatrolRawardItemList + #self.SelectedPatrolRawardItemList
  if RewardCount > 0 then
    self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolReward.UniFallView:BP_ReSetItems(RewardCount)
  end
end

function c_UMG_RealtySystem_CharacterList:StationTeamListChange()
  local PatrolUIData
  local AvatarWidget = self.WidgetBP.UMG_RealtySystem_Details_Stationed.UMG_RS_StationedTeam.UMG_RealtySystem_AvatarBtn
  local StationUIDataListIndex = self.StationTeamSelected[1]
  if StationUIDataListIndex then
    PatrolUIData = self.PatrolUIDataList[StationUIDataListIndex]
    if not PatrolUIData then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:StationTeamListChange PatrolUIData is nil! StationUIDataListIndex:%s", StationUIDataListIndex)
      return
    end
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_SW_State_ActiveWidgetIndex = 1
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_Profit_Text", self.ParentSubModule.SubModuleConfig.LocID.StationReward)
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_ProfitFigure_Text = PatrolUIData.EffectDesc
    AvatarWidget.WidgetSwitcher:SetActiveWidgetIndex(0)
    AvatarWidget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Collapsed)
    local HeadIcon
    if self.PlayerDetailDataModule then
      HeadIcon = self.PlayerDetailDataModule:GetCharacterHeadIconFromTable(PatrolUIData.CharacterID)
    end
    if HeadIcon then
      self.IconLoader:LoadIcon(HeadIcon, self, self.SetTextureAsset, AvatarWidget.Icon_Avatar)
    end
    AvatarWidget.Img_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
    AvatarWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_SW_State_ActiveWidgetIndex = 0
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_NotStationed_Text", self.ParentSubModule.SubModuleConfig.LocID.StationReward)
    AvatarWidget.WidgetSwitcher:SetActiveWidgetIndex(1)
    AvatarWidget.Img_Highlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    AvatarWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  for i = 1, #self.PatrolUIDataList do
    local RoleWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if RoleWidget then
      if _SP.SPUtil.TableContains(self.StationTeamSelected, i) then
        local key
        for k, v in ipairs(self.StationTeamSelected) do
          if v == i then
            key = k
            break
          end
        end
        if key then
          RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          RoleWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          RoleWidget.Overlay:SetVisibility(UE.ESlateVisibility.Collapsed)
        else
          _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:StationTeamListChange i is nil! i:%s", i)
        end
      else
        RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.Collapsed)
        RoleWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:StationTeamListChange RoleWidget is nil! i:%s", i)
    end
  end
  if #self.StationTeamSelected >= self.SlotNum then
    if not PatrolUIData then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:StationTeamListChange PatrolUIData is nil!")
      return
    end
    if PatrolUIData.CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.SelfStationed then
      self.WidgetBinding.UMG_RealtySystem_Details_Stationed_SW_Btn_ActiveWidgetIndex = 1
      self.WidgetBinding.UMG_RealtySystem_Details_Stationed_Btn_Remove_bDisable = false
      self.WidgetBinding.UMG_RealtySystem_Details_Stationed_Btn_Remove_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_Btn_Remove_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.StartRemove)
    else
      self.WidgetBinding.UMG_RealtySystem_Details_Stationed_SW_Btn_ActiveWidgetIndex = 0
      self.WidgetBinding.UMG_RealtySystem_Details_Stationed_Btn_Stationed_bDisable = false
      self.WidgetBinding.UMG_RealtySystem_Details_Stationed_Btn_Stationed_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_Btn_Stationed_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.StartStation)
    end
  else
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_SW_Btn_ActiveWidgetIndex = 0
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_Btn_Stationed_bDisable = true
    self.WidgetBinding.UMG_RealtySystem_Details_Stationed_Btn_Stationed_Visibility = UE.ESlateVisibility.HitTestInvisible
    self:SetWidgetLuaBindingLocalizedText("UMG_RealtySystem_Details_Stationed_Btn_Stationed_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.StartStation)
  end
end

function c_UMG_RealtySystem_CharacterList:OnTabClick(DelegateID, Index, CharacterWorkState)
  if CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Patrol or CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Stationed then
    if CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Patrol then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.Patrolling)
    else
      self.PopupModule:ShowToastWidgetByID(1920100278)
    end
    return
  end
  if self.CharacterWorkType == self.ParentSubModule.SubModuleConfig.ECharacterWorkType.Patrol then
    if _SP.SPUtil.TableContains(self.PatrolTeamSelected, Index) then
      local key
      for k, v in ipairs(self.PatrolTeamSelected) do
        if v == Index then
          key = k
          break
        end
      end
      if key then
        table.remove(self.PatrolTeamSelected, key)
        self:TeamListChange()
      else
        _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnTabClick key is nil! Index:%s", Index)
      end
      return
    end
    if #self.PatrolTeamSelected >= self.SlotNum then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.PatrolTeamFull)
      return
    end
    local LastLen = #self.PatrolTeamSelected
    self.PatrolTeamSelected[LastLen + 1] = Index
    self:TeamListChange()
  else
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.StationTeamSelected and self.StationTeamSelected[1] and self.StationTeamSelected[1] == Index then
      return
    end
    if _SP.SPUtil.TableContains(self.StationTeamSelected, Index) then
      local key
      for k, v in ipairs(self.StationTeamSelected) do
        if v == Index then
          key = k
          break
        end
      end
      if key then
        table.remove(self.StationTeamSelected, key)
        self:StationTeamListChange()
      else
        _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnTabClick key is nil! Index:%s", Index)
      end
      return
    end
    self.StationTeamSelected[1] = Index
    self:StationTeamListChange()
  end
end

function c_UMG_RealtySystem_CharacterList:OnAttrEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnAttrEntryInitialized Widget is nil!")
    return
  end
  if not self.ElementRequirementList[Index] and not self.IdentityRequirementList[Index - #self.ElementRequirementList] then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnAttrEntryInitialized Index Error! Index: %s", Index)
    return
  end
  Widget.Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.ElementRequirementList[Index] then
    local Img_Attribute_IconPath = self:GetElementIconColor(self.ElementRequirementList[Index].ElementType)
    if Img_Attribute_IconPath then
      self.IconLoader:LoadIcon(Img_Attribute_IconPath, self, self.SetTextureAsset, Widget.Icon)
    end
    local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.RequimentCount)
    local ContentText = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, self.ElementRequirementList[Index].Count)
    Widget.Text_Num:SetText(ContentText)
  elseif self.IdentityRequirementList[Index - #self.ElementRequirementList] then
    local Img_Identity_IconPath = self:GetIdentity_IconPath(self.IdentityRequirementList[Index - #self.ElementRequirementList].Identity)
    if Img_Identity_IconPath then
      self.IconLoader:LoadIcon(Img_Identity_IconPath, self, self.SetTextureAsset, Widget.Icon)
    end
    local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.RequimentCount)
    local ContentText = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, self.IdentityRequirementList[Index - #self.ElementRequirementList].Count)
    Widget.Text_Num:SetText(ContentText)
  end
  Widget.Text_Num:SetColorAndOpacity(Widget.TextColor[2])
end

function c_UMG_RealtySystem_CharacterList:OnAttrEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_CharacterList:OnTeamEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnTeamEntryInitialized Widget is nil!")
    return
  end
  Widget.WidgetSwitcher:SetActiveWidgetIndex(1)
  Widget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Badge:SetVisibility(UE.ESlateVisibility.Collapsed)
  if 1 == Index then
    Widget.Img_Highlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Img_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.TeamClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamClickBind[Index])
    self.TeamClickBind[Index] = nil
  end
  self.TeamClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTeamClick, Index)
end

function c_UMG_RealtySystem_CharacterList:OnTeamEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TeamClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamClickBind[Index])
    self.TeamClickBind[Index] = nil
  end
end

function c_UMG_RealtySystem_CharacterList:OnRewardEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRewardEntryInitialized Widget is nil!")
    return
  end
  local RawardLen = #self.PatrolRawardItemList
  local ExtraRawardLen = Index - RawardLen
  if not self.PatrolRawardItemList[Index] and not self.SelectedPatrolRawardItemList[ExtraRawardLen] then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRewardEntryInitialized Index Error! Index: %s", Index)
    return
  end
  local IsExtraRaward = false
  local RawardItem
  if self.PatrolRawardItemList[Index] then
    RawardItem = self.PatrolRawardItemList[Index]
  elseif self.SelectedPatrolRawardItemList[ExtraRawardLen] then
    RawardItem = self.SelectedPatrolRawardItemList[ExtraRawardLen]
    IsExtraRaward = true
  end
  if not RawardItem then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRewardEntryInitialized RawardItem is nil! Index: %s", Index)
    return
  end
  if not RawardItem.ItemID or not RawardItem.Count then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRewardEntryInitialized not RawardItem.ItemID or not RawardItem.Count! Index: %s", Index)
    return
  end
  local ItemListIds = {}
  for i = 1, #self.PatrolRawardItemList do
    local PatrolRawardItem = self.PatrolRawardItemList[i]
    if PatrolRawardItem and PatrolRawardItem.ItemID then
      table.insert(ItemListIds, PatrolRawardItem.ItemID)
    end
  end
  for i = 1, #self.SelectedPatrolRawardItemList do
    local PatrolRawardItem = self.SelectedPatrolRawardItemList[i]
    if PatrolRawardItem and PatrolRawardItem.ItemID then
      table.insert(ItemListIds, PatrolRawardItem.ItemID)
    end
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RawardItem.ItemID, RawardItem.Count, nil, true)
  if RawardItem.IsFragment and RawardItem.FragHouseID and self.HouseModule:IsFragmentFull(RawardItem.FragHouseID) then
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.FragmentFull))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[3])
    end
  elseif RawardItem.Probability then
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(string.format("%.0f%%", RawardItem.Probability * 100))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[2])
    end
  elseif IsExtraRaward then
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ExtraTag))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[1])
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:OnRewardEntryInitialized CornerTagWidget is nil!")
    end
  else
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.TabPatrolRewardClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabPatrolRewardClickBind[Index])
  end
  self.TabPatrolRewardClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, Index, ItemListIds)
  if self.TabPatrolRewardClickBindGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabPatrolRewardClickBindGamepad)
  end
  self.TabPatrolRewardClickBindGamepad = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_RealtySystem_Details_Patrol.UMG_RS_PatrolReward.Gamepad_Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, 1, ItemListIds)
end

function c_UMG_RealtySystem_CharacterList:OnRewardEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_CharacterList:OnTabPatrolBtnClicked(DelegateID, Index, ItemListIds)
  self.PopupModule:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = Index}, "c_UMG_RealtySystem_CharacterList")
end

function c_UMG_RealtySystem_CharacterList:OnTeamClick(DelegateID, Index)
  local RoleIndex = self.PatrolTeamSelected[Index]
  if RoleIndex then
    table.remove(self.PatrolTeamSelected, Index)
    self:TeamListChange()
  end
end

function c_UMG_RealtySystem_CharacterList:OnStationClick(DelegateID, Index)
  local RoleIndex = self.StationTeamSelected[Index]
  if RoleIndex then
    table.remove(self.StationTeamSelected, Index)
    self:StationTeamListChange()
  end
end

function c_UMG_RealtySystem_CharacterList:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_CharacterList:BindEvent_Btn_Close_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RealtySystem_CharacterList:TryReopenPatrolOverviewOnClose()
  local bReturnOverview = self.RealtyPatrol and self.RealtyPatrol:GetReturnPatrolOverviewOnClose()
  if bReturnOverview then
    self.RealtyPatrol:ClearReturnPatrolOverviewOnClose()
    self.ParentSubModule:ReopenPatrolOverviewUIDelayed()
  end
end

function c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent()
  if #self.PatrolTeamSelected ~= self.SlotNum then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent self.PatrolTeamSelected or self.SlotNum invalid! self.PatrolTeamSelected: %s self.SlotNum: %s", self.PatrolTeamSelected, self.SlotNum)
    return
  end
  self.CharacterUIDList = {}
  self.CIDListOnStationed = {}
  self.InstIDListOnStationed = {}
  for i = 1, #self.PatrolTeamSelected do
    local PatrolUIDataListIndex = self.PatrolTeamSelected[i]
    local PatrolUIData = self.PatrolUIDataList[PatrolUIDataListIndex]
    if PatrolUIData then
      table.insert(self.CharacterUIDList, PatrolUIData.CharacterInstID)
      if PatrolUIData.CharacterWorkState ~= self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Free and PatrolUIData.CharacterWorkState ~= self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Stationed then
        _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent CharacterWorkState invalid! CharacterWorkState: %s", PatrolUIData.CharacterWorkState)
        return
      end
      if PatrolUIData.CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Stationed then
        table.insert(self.CIDListOnStationed, PatrolUIData.CharacterID)
        table.insert(self.InstIDListOnStationed, PatrolUIData.CharacterInstID)
      end
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent PatrolUIData invalid! PatrolUIDataListIndex: %s", PatrolUIDataListIndex)
      return
    end
  end
  if #self.CIDListOnStationed > 0 then
    if self:GetOtherSubModule("Popup") then
      local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PatrolPopHintTitle)
      local NmaeStr = ""
      for i = 1, #self.CIDListOnStationed do
        local Name = self:GetCharacterDisplayName(self.CIDListOnStationed[i])
        if 1 ~= i then
          NmaeStr = NmaeStr .. "\227\128\129" .. Name
        else
          NmaeStr = NmaeStr .. Name
        end
      end
      local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PatrolPopHintContent)
      local ContentText = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, NmaeStr)
      args.content = ContentText
      args.confirmCallBack = self.ConfirmPatrol
      args.cancelCallBack = self.Cancel
      args.luaObject = self
      if popup then
        popup:OnOpenDialog(args)
      else
        _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent PopupSystem is nil!")
      end
    else
      _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent PopupModule is nil!")
    end
  else
    self.HouseModule:StartDispatch(self.HouseID, self.CharacterUIDList)
    self.ViewModel:CloseWidget(self.WidgetName)
    self.ParentSubModule:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.PatrolBegun)
  end
end

function c_UMG_RealtySystem_CharacterList:ConfirmPatrol()
  local CancelHourseIDList = {}
  for i = 1, #self.InstIDListOnStationed do
    local IsCharacterDispatching, HouseID = self.HouseModule:IsCharacterDispatching(self.InstIDListOnStationed[i])
    if IsCharacterDispatching then
      table.insert(CancelHourseIDList, HouseID)
    else
      _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: ConfirmPatrol IsCharacterDispatching invalid! self.CharacterUIDList[i]: %s", self.CharacterUIDList[i])
      return
    end
  end
  if #CancelHourseIDList <= 0 then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: ConfirmPatrol IsCharacterDispatching #CancelHourseIDList <= 0!")
    return
  end
  for i = 1, #CancelHourseIDList do
    self.HouseModule:CancelDispatch(CancelHourseIDList[i])
  end
  self.HouseModule:StartDispatch(self.HouseID, self.CharacterUIDList)
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ParentSubModule:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.PatrolBegun)
end

function c_UMG_RealtySystem_CharacterList:Cancel()
end

function c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent()
  if #self.StationTeamSelected ~= self.SlotNum then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent self.StationTeamSelected or self.SlotNum invalid! self.StationTeamSelected: %s self.SlotNum: %s", self.StationTeamSelected, self.SlotNum)
    return
  end
  local PatrolUIData
  self.CharacterUIDList = {}
  self.CIDListOnStationed = {}
  self.InstIDListOnStationed = {}
  for i = 1, #self.StationTeamSelected do
    local PatrolUIDataListIndex = self.StationTeamSelected[i]
    PatrolUIData = self.PatrolUIDataList[PatrolUIDataListIndex]
    if PatrolUIData then
      table.insert(self.CharacterUIDList, PatrolUIData.CharacterInstID)
      if PatrolUIData.CharacterWorkState ~= self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Free and PatrolUIData.CharacterWorkState ~= self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Stationed then
        _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent CharacterWorkState invalid! CharacterWorkState: %s", PatrolUIData.CharacterWorkState)
        return
      end
      if PatrolUIData.CharacterWorkState == self.ParentSubModule.SubModuleConfig.ECharacterWorkState.Stationed then
        table.insert(self.CIDListOnStationed, PatrolUIData.CharacterID)
        table.insert(self.InstIDListOnStationed, PatrolUIData.CharacterInstID)
      end
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent PatrolUIData invalid! PatrolUIDataListIndex: %s", PatrolUIDataListIndex)
      return
    end
  end
  if 1 ~= #self.StationTeamSelected or 1 ~= self.SlotNum then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent #self.StationTeamSelected ~= 1 or self.SlotNum ~= 1")
    return
  end
  if not PatrolUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent PatrolUIData invalid!")
    return
  end
  if #self.CIDListOnStationed > 0 then
    if self:GetOtherSubModule("Popup") then
      local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.StationPopHintTitle)
      local NmaeStr = ""
      for i = 1, #self.CIDListOnStationed do
        NmaeStr = self:GetCharacterDisplayName(self.CIDListOnStationed[i])
      end
      local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.StationPopHintContent)
      local TargetHouseName, SourceHouseName
      local IsCharacterDispatching, TargetHouseID = self.HouseModule:IsCharacterDispatching(PatrolUIData.CharacterInstID)
      if not IsCharacterDispatching then
        _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent IsCharacterDispatching invalid! PatrolUIData.CharacterInstID: %s", PatrolUIData.CharacterInstID)
        return
      end
      TargetHouseName = self:GetHouseName(TargetHouseID)
      SourceHouseName = self:GetHouseName(self.HouseID)
      TargetHouseName = TargetHouseName and _SP.MultiLanguageManager:GetLanguageTransData(TargetHouseName)
      SourceHouseName = SourceHouseName and _SP.MultiLanguageManager:GetLanguageTransData(SourceHouseName)
      local ContentText = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, NmaeStr, TargetHouseName, SourceHouseName)
      args.content = ContentText
      args.confirmCallBack = self.ConfirmStation
      args.cancelCallBack = self.Cancel
      args.luaObject = self
      if popup then
        popup:OnOpenDialog(args)
      else
        _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent PopupSystem is nil!")
      end
    else
      _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent PopupModule is nil!")
    end
  else
    self.HouseModule:StartDispatch(self.HouseID, self.CharacterUIDList)
    self.ViewModel:CloseWidget(self.WidgetName)
    self.ParentSubModule:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.EmployeeStationed)
  end
end

function c_UMG_RealtySystem_CharacterList:ConfirmStation()
  local CancelHourseIDList = {}
  for i = 1, #self.InstIDListOnStationed do
    local IsCharacterDispatching, HouseID = self.HouseModule:IsCharacterDispatching(self.InstIDListOnStationed[i])
    if IsCharacterDispatching then
      table.insert(CancelHourseIDList, HouseID)
    else
      _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: ConfirmStation IsCharacterDispatching invalid! self.CharacterUIDList[i]: %s", self.CharacterUIDList[i])
      return
    end
  end
  if #CancelHourseIDList <= 0 then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList: ConfirmStation IsCharacterDispatching #CancelHourseIDList <= 0!")
    return
  end
  for i = 1, #CancelHourseIDList do
    self.HouseModule:CancelDispatch(CancelHourseIDList[i])
  end
  self.HouseModule:StartDispatch(self.HouseID, self.CharacterUIDList)
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ParentSubModule:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.EmployeeStationed)
end

function c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Remove_ButtonClickedEvent()
  if #self.StationTeamSelected ~= self.SlotNum then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Remove_ButtonClickedEvent self.StationTeamSelected or self.SlotNum invalid! self.StationTeamSelected: %s self.SlotNum: %s", self.StationTeamSelected, self.SlotNum)
    return
  end
  if 1 ~= #self.StationTeamSelected or 1 ~= self.SlotNum then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Remove_ButtonClickedEvent #self.StationTeamSelected ~= 1 or self.SlotNum ~= 1")
    return
  end
  local PatrolUIDataIndex = self.StationTeamSelected[1]
  local PatrolUIData = self.PatrolUIDataList[PatrolUIDataIndex]
  if not PatrolUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent PatrolUIData invalid! PatrolUIDataIndex: %s", PatrolUIDataIndex)
    return
  end
  if PatrolUIData.CharacterWorkState ~= self.ParentSubModule.SubModuleConfig.ECharacterWorkState.SelfStationed then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent CharacterWorkState invalid! CharacterWorkState: %s", PatrolUIData.CharacterWorkState)
    return
  end
  self.HouseModule:CancelDispatch(self.HouseID)
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RealtySystem_CharacterList:OnDispatchChangedFunc(HouseSingleInfo)
  if HouseSingleInfo.house_id == self.HouseID then
    if #HouseSingleInfo.char_uid <= 0 then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.StationRemoved)
    end
    if self.DispatchChangedID then
      self.HouseModule:UnRegisterOnDispatchChanged(self.DispatchChangedID)
      self.DispatchChangedID = nil
    end
    self.RealtyPatrol:PatrolUIDataUpdate()
    self.PatrolUIDataList = self.RealtyPatrol:GetPatrolUIDataList()
    local count = #self.PatrolUIDataList
    if count < 0 then
      self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBP.UniFallView:BP_ReSetItems(count)
    end
  end
end

function c_UMG_RealtySystem_CharacterList:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.ViewModel:CloseWidget(self.WidgetName)
    return true
  end
  return false
end

return c_UMG_RealtySystem_CharacterList
