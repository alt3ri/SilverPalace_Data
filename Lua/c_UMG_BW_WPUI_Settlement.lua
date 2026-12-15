local c_UMG_BW_WPUI_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Settlement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_FinishTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ProgressNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_GetNum_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_VipNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BattleOrder_LV_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AddNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_GetNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Gem_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Gem_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Gem_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Blessing_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Blessing_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Blessing_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Relics_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Relics_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Relics_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Again_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Again_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Smoke_Color2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Fail_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Finish_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Smoke_Color1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    VX_Tint_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    VX_Tint_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    VX_Tint_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    VX_Tint_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    VX_Tint_5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    VX_Tint_6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Line_Fail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Line_Finish_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_GetTip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_GetTip_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Team_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Vip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Vip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Construct_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Construct_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Points_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_186_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.List_Team_Text_Name_Text = ""
  self.WidgetBinding.List_Gem_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text = ""
  self.WidgetBinding.List_Gem_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = "0"
  self.WidgetBinding.List_Gem_UniFallView_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.List_Blessing_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text = ""
  self.WidgetBinding.List_Blessing_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = "0"
  self.WidgetBinding.List_Blessing_UniFallView_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.List_Relics_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text = ""
  self.WidgetBinding.List_Relics_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = "0"
  self.WidgetBinding.List_Relics_UniFallView_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_GetTip_1_Text = ""
  self.WidgetBinding.Text_GetNum_Text = ""
  self.WidgetBinding.Text_GetTip = ""
  self.WidgetBinding.Text_GetNum = ""
  self.WidgetBinding.CanvasPanel_GetTip_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_VipNumber_Text = "0"
  self:SetWidgetLuaBindingLocalizedText("List_Team_Text_Name_Text", 1910000028)
  self:SetWidgetLuaBindingLocalizedText("List_Gem_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text", 1910000185)
  self:SetWidgetLuaBindingLocalizedText("List_Blessing_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text", 1910000029)
  self:SetWidgetLuaBindingLocalizedText("List_Relics_UMG_BW_WPUI_Settlement_Entry_Title_Text_Name_Text", 1910000031)
  self:SetWidgetLuaBindingLocalizedText("Text_GetTip_1_Text", 1910000186)
  self.SettlementUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterSettlementUI")
  self.SettlementInfo = {}
  self.BondTable = {}
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CharacterClickBind = {}
  self.BondBtnBind = {}
  self.CreatureBtnBind = {}
  self.GemControllerMap = {}
  self.BlessingControllerMap = {}
  self.RelicsControllerMap = {}
  self.IsPlayerWeeklyCreditMax = false
  self.IsTalentPointMax = false
  self.IsBattlePassLevelMax = false
  self.BattlePassModule = self:GetOtherSubModule("BattlePass")
  if not self.BattlePassModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : BattlePassModule is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : PlayerDetailSystem is nil")
    return
  end
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not self.PlatformUIModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : PlatformUIModule is nil")
    return
  end
  self.WPSettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  if self.WPSettlementModule == nil then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : WPSettlementModule is nil")
    return
  end
  self.BondViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bond.UniFallView.BP_OnEntryInitialized, self, self.OnBondInitialized)
  self.BondViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bond.UniFallView.BP_OnEntryReleased, self, self.OnBondReleased)
  self.CreatureViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_SC.UniFallView.BP_OnEntryInitialized, self, self.OnCreatureInitialized)
  self.CreatureViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_SC.UniFallView.BP_OnEntryReleased, self, self.OnCreatureReleased)
  self.OnEntryInitializedHandle_Gem = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Gem.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized_Gem)
  self.OnEntryReleasedHandle_Gem = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Gem.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased_Gem)
  self.OnEntryInitializedHandle_Blessing = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Blessing.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized_Blessing)
  self.OnEntryReleasedHandle_Blessing = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Blessing.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased_Blessing)
  self.OnEntryInitializedHandle_Relics = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Relics.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized_Relics)
  self.OnEntryReleasedHandle_Relics = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Relics.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased_Relics)
  self.BPTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.BPTimer:Bind(self, self.UpdateExp)
end

function c_UMG_BW_WPUI_Settlement:OnUnInitialize()
  self.SettlementInfo = {}
  self.BondTable = {}
  for k, v in pairs(self.CharacterClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.CharacterClickBind = {}
  for k, v in pairs(self.BondBtnBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Click)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Hover)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Unhover)
  end
  self.BondBtnBind = {}
  for k, v in pairs(self.CreatureBtnBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Click)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Hover)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Unhover)
  end
  self.CreatureBtnBind = {}
  for _, GemController in pairs(self.GemControllerMap) do
    GemController:Release()
  end
  self.GemControllerMap = {}
  for _, BlessingController in pairs(self.BlessingControllerMap) do
    BlessingController:Release()
  end
  self.BlessingControllerMap = {}
  for _, RelicsController in pairs(self.RelicsControllerMap) do
    RelicsController:Release()
  end
  self.RelicsControllerMap = {}
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondViewReleasedHandle)
  self.WidgetBP.List_Bond.UniFallView:ClearItems()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CreatureViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CreatureViewReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle_Gem)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryReleasedHandle_Gem)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle_Blessing)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryReleasedHandle_Blessing)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle_Relics)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryReleasedHandle_Relics)
  self.WidgetBP.List_SC.UniFallView:ClearItems()
end

function c_UMG_BW_WPUI_Settlement:InitSettlement(SettlementInfo)
  self.SettlementInfo = SettlementInfo
  self:InitCharacterList()
  self:InitBPData()
  local BondTable = self.SettlementInfo.Resource.Bonds
  self.BondTable = {}
  self.BondTable = self.SettlementUISystem:RebuildBondTable(BondTable)
  self.WidgetBP.List_Bond.UniFallView:BP_SetListItems(#self.BondTable)
  self:SetWidgetLuaBindingValue("Text_SettlementBondNum", #self.BondTable)
  local BondListVis = 0 == #self.BondTable and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Vis_SettlementBond", BondListVis)
  self.CreatureTable = self.SettlementInfo.Resource.BionicsIDs
  self.WidgetBP.List_SC.UniFallView:BP_SetListItems(#self.CreatureTable)
  self:SetWidgetLuaBindingValue("Text_SettlementSC_Num", #self.CreatureTable)
  local CreatureListVis = 0 == #self.CreatureTable and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Vis_SettlementSC", CreatureListVis)
  self:InitProgressText()
  local WPInfo = self.SettlementUISystem:AnalysisWPID(self.SettlementInfo.EntryID)
  self:SetWidgetLuaBindingLocalizedText("Text_Name", WPInfo.Name)
  local Difficulty = WPInfo.Difficulty
  local RomanText = self:Trans2Roman(Difficulty)
  self:SetWidgetLuaBindingLocalizedText("Text_ProgressTitle_Text", 1910000038, nil, RomanText)
  local rowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, WPInfo.WantedPosterID)
  if rowData then
    local ItemUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, rowData.CurrencyID)
    if ItemUIConfig then
      self.IconLoad:LoadIcon(ItemUIConfig.Icon, self, self.OnLoadedTexture, self.WidgetBP.Img_Icon)
    end
  end
  self:SetWidgetLuaBindingValue("Text_GetNum_Text", self.SettlementInfo.Resource.CoinsTotal)
  self:InitGemList()
  self:InitBlessingList()
  self:InitRelicsList()
  self:InitTalentPoint()
  local CurWPWeeklyCredit = self.SettlementUISystem:GetCurWPWeeklyPoints()
  local PlayerWeeklyCreditMax, PlayerWeeklyCredit = self.SettlementUISystem:GetPlayerWeeklyCredit()
  if PlayerWeeklyCreditMax and PlayerWeeklyCreditMax == PlayerWeeklyCredit and 0 == CurWPWeeklyCredit then
    self.IsPlayerWeeklyCreditMax = true
    self.WidgetBinding.SizeBox_Construct_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.SizeBox_Construct_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingLocalizedText("Text_GetNum_1_Text", 1910000036, nil, CurWPWeeklyCredit)
  if self.IsPlayerWeeklyCreditMax and self.IsTalentPointMax and self.IsBattlePassLevelMax then
    self.WidgetBinding.Image_186_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Image_186_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  local bIsFinish = self.SettlementInfo.Victory
  local VXColor = _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
  if bIsFinish then
    self:SetWidgetLuaBindingLocalizedText("Text_FinishTitle_Text", 1910000039)
    self:SetWidgetLuaBindingValue("Vis_SettlementFinish", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Finish_Circle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Line_Finish_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Vis_SettlementFail", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Fail_Circle_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Line_Fail_Visibility", UE.ESlateVisibility.Collapsed)
    local Color = _SP.UIUtil.HexToFLinearColor("BCA86BFF")
    self:SetWidgetLuaBindingValue("Smoke_Color1_ColorAndOpacity", Color)
    self:SetWidgetLuaBindingValue("Smoke_Color2_ColorAndOpacity", Color)
    VXColor = _SP.UIUtil.HexToFLinearColor("BCA86BFF")
  else
    self:SetWidgetLuaBindingLocalizedText("Text_FinishTitle_Text", 1910000040)
    self:SetWidgetLuaBindingValue("Vis_SettlementFinish", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Finish_Circle_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Line_Finish_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_SettlementFail", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Fail_Circle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Line_Fail_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local Color = _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
    self:SetWidgetLuaBindingValue("Smoke_Color1_ColorAndOpacity", Color)
    self:SetWidgetLuaBindingValue("Smoke_Color2_ColorAndOpacity", Color)
    VXColor = _SP.UIUtil.HexToFLinearColor("2C2D36FF")
  end
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    self:SetWidgetLuaBindingValue("Btn_Again_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Again_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingValue("VX_Tint_1_ColorAndOpacity", VXColor)
  self:SetWidgetLuaBindingValue("VX_Tint_2_ColorAndOpacity", VXColor)
  self:SetWidgetLuaBindingValue("VX_Tint_3_ColorAndOpacity", VXColor)
  self:SetWidgetLuaBindingValue("VX_Tint_4_ColorAndOpacity", VXColor)
  self:SetWidgetLuaBindingValue("VX_Tint_5_ColorAndOpacity", VXColor)
  self:SetWidgetLuaBindingValue("VX_Tint_6_ColorAndOpacity", VXColor)
  self:SetWidgetLuaBindingLocalizedText("Text_LevelTitle", 1910000035)
  self:SetWidgetLuaBindingLocalizedText("Text_SettlementRole", 1910000028)
  self:SetWidgetLuaBindingLocalizedText("Text_SettlementBond", 1910000030)
  self:SetWidgetLuaBindingLocalizedText("Text_SettlementSC", 1910000032)
  self:SetWidgetLuaBindingLocalizedText("Text_ContinueTip", 1910000034)
  self:SetWidgetLuaBindingLocalizedText("Text_Handle_Key", 1910000166)
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Text_Info_Text", 1910000261)
  self:SetWidgetLuaBindingLocalizedText("Btn_Again_Text_Info_Text", 1910000021)
  self:SetWidgetLuaBindingLocalizedText("Text_Construct_Text", 1910000240)
  self:SetWidgetLuaBindingLocalizedText("Text_Vip_Text", 1910000220)
  self:SetWidgetLuaBindingLocalizedText("Text_Points_Text", 1910000150)
  local ConstructIconPath = self.SettlementUISystem:GetCreatureIconPath("CreatureEveryWeek")
  if ConstructIconPath then
    self.IconLoad:LoadIcon(ConstructIconPath, self, self.OnLoadedTexture, self.WidgetBP.Image_1)
  end
  local VipIconPath = self.SettlementUISystem:GetCreatureIconPath("CreatureVip")
  if VipIconPath then
    self.IconLoad:LoadIcon(VipIconPath, self, self.OnLoadedTexture, self.WidgetBP.Image_125)
  end
end

function c_UMG_BW_WPUI_Settlement:OnCharacterReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.CharacterClickBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterClickBind[TableIndex])
    self.CharacterClickBind[TableIndex] = nil
  end
end

function c_UMG_BW_WPUI_Settlement:OnCharacterClick(DelegateID, TableIndex)
end

function c_UMG_BW_WPUI_Settlement:OnShow()
  self.BPTimer:Start(true, 0.02)
  local bIsFinish = self.SettlementInfo.Victory
  local AnimName = bIsFinish and self.WidgetBP.Complete_In or self.WidgetBP.Stop_In
  self.WidgetBP:StopAnimation(AnimName)
  self.WidgetBP:PlayAnimation(AnimName)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RefreshTeamInfo()
  self:Frous2FirstItem()
end

function c_UMG_BW_WPUI_Settlement:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  if self.TestTeamController then
    self.TestTeamController:Release()
    self.TestTeamController = nil
  end
  self.BPTimer:UnBind()
end

function c_UMG_BW_WPUI_Settlement:OnBlessingClick(TableIndex, Widget)
  local BlessingID = self.BlessingInfoList[TableIndex]
  if self.WPSettlementModule and Widget then
    self.WPSettlementModule:ShowBlessTips(Widget, BlessingID)
  end
end

function c_UMG_BW_WPUI_Settlement:OnBondInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local BondInfo = self.BondTable[TableIndex]
  if BondInfo and BondInfo.IconPath then
    self.IconLoad:LoadIcon(BondInfo.IconPath, self, self.OnLoadIcon, self.WidgetBP.List_Bond.UniFallView, TableIndex, "img_icon")
  end
  local Rare = BondInfo.Level
  local ColorTemp = {
    "2A2A2AFF",
    "309C45FF",
    "083F4CFF",
    "341874FF",
    "936B12FF"
  }
  local Color = _SP.UIUtil.HexToFLinearColor(ColorTemp[Rare])
  Widget.Fx_img_icon_bg_quality:SetColorAndOpacity(Color)
  Widget.img_icon_bg_quality:SetColorAndOpacity(Color)
  self.BondBtnBind[TableIndex] = {}
  self.BondBtnBind[TableIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnBondClick, TableIndex)
  self.BondBtnBind[TableIndex].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, self.OnBtnHover, self.WidgetBP.List_Bond.UniFallView, TableIndex)
  self.BondBtnBind[TableIndex].Unhover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnhovered, self, self.OnBtnUnhover, self.WidgetBP.List_Bond.UniFallView, TableIndex)
end

function c_UMG_BW_WPUI_Settlement:OnBondReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.BondBtnBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondBtnBind[TableIndex].Click)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondBtnBind[TableIndex].Hover)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondBtnBind[TableIndex].Unhover)
    self.BondBtnBind[TableIndex] = nil
  end
end

function c_UMG_BW_WPUI_Settlement:OnBondClick(DelegateID, TableIndex)
  local BondInfo = self.BondTable[TableIndex]
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Bond", {
    BondInfo.BondID,
    BondInfo.Point
  }, false)
end

function c_UMG_BW_WPUI_Settlement:OnRelicClick(TableIndex, Widget)
  local RelicsID = self.RelicTable[TableIndex]
  if self.WPSettlementModule ~= nil then
    self.WPSettlementModule:ShowRelicsTips(Widget, RelicsID)
  end
end

function c_UMG_BW_WPUI_Settlement:OnCreatureInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local CreatureID = self.CreatureTable[TableIndex]
  local CreatureInfo = self.SettlementUISystem:GetCreatureInfo(CreatureID)
  if CreatureInfo and CreatureInfo.IconPath_S then
    self.IconLoad:LoadIcon(CreatureInfo.IconPath_S, self, self.OnLoadIcon, self.WidgetBP.List_SC.UniFallView, TableIndex, "img_icon")
  end
  local Rare = CreatureInfo.Quality
  local LinearColor, LinearColor_Bg, LinearColor_Slot = self:ColorMap(Rare)
  Widget.img_icon_bg_quality:SetColorAndOpacity(LinearColor_Slot)
  self.CreatureBtnBind[TableIndex] = {}
  self.CreatureBtnBind[TableIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Bionic.OnClicked, self, self.OnCreatureClick, TableIndex)
  self.CreatureBtnBind[TableIndex].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Bionic.OnHovered, self, self.OnBtnHover, self.WidgetBP.List_SC.UniFallView, TableIndex)
  self.CreatureBtnBind[TableIndex].Unhover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Bionic.OnUnhovered, self, self.OnBtnUnhover, self.WidgetBP.List_SC.UniFallView, TableIndex)
end

function c_UMG_BW_WPUI_Settlement:OnCreatureReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.CreatureBtnBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CreatureBtnBind[TableIndex].Click)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CreatureBtnBind[TableIndex].Hover)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CreatureBtnBind[TableIndex].Unhover)
    self.CreatureBtnBind[TableIndex] = nil
  end
end

function c_UMG_BW_WPUI_Settlement:OnCreatureClick(DelegateID, TableIndex)
  local CreatureID = self.CreatureTable[TableIndex]
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Creature", {CreatureID}, false)
end

function c_UMG_BW_WPUI_Settlement:OnLoadIcon(Texture, ListView, Index, ChildName)
  if not Texture then
    return
  end
  local Widget = ListView:GetEntryWidgetFromItem(Index - 1)
  if Widget and Widget[ChildName] then
    Widget[ChildName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BW_WPUI_Settlement:BindEvent_Btn_Exit_ButtonClickedEvent()
  if not self.WPSettlementModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : WantedPosterSettlement_SubModule is nil")
    return
  end
  self.WPSettlementModule:CloseWPSettlementUI()
end

function c_UMG_BW_WPUI_Settlement:Trans2Roman(Num)
  if Num <= 0 or Num >= 4000 then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : Trans2Roman Num is Over Range")
    return "I"
  end
  local RomanNumerals = {
    {1000, "M"},
    {900, "CM"},
    {500, "D"},
    {400, "CD"},
    {100, "C"},
    {90, "XC"},
    {50, "L"},
    {40, "XL"},
    {10, "X"},
    {9, "IX"},
    {5, "V"},
    {4, "IV"},
    {1, "I"}
  }
  local Result = ""
  for _, pair in ipairs(RomanNumerals) do
    local value, symbol = pair[1], pair[2]
    while Num >= value do
      Result = Result .. symbol
      Num = Num - value
    end
  end
  return Result
end

function c_UMG_BW_WPUI_Settlement:ColorMap(Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local LinearColor_Bg = UE.FLinearColor(1, 1, 1, 1)
  local LinearColor_Slot = UE.FLinearColor(1, 1, 1, 1)
  local CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Green
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
  end
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, CurWantedPosterQualityColor)
  if WantedPosterQualityColorConfig then
    if WantedPosterQualityColorConfig.Color then
      LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.Color .. "FF")
    end
    if WantedPosterQualityColorConfig.BackgroundColor then
      LinearColor_Bg = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.BackgroundColor .. "FF")
    end
    if WantedPosterQualityColorConfig.SlotColor then
      LinearColor_Slot = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.SlotColor .. "FF")
    end
  end
  return LinearColor, LinearColor_Bg, LinearColor_Slot
end

function c_UMG_BW_WPUI_Settlement:OnBtnHover(DelegateID, List, Index)
  local Widget = List:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BW_WPUI_Settlement:OnBtnUnhover(DelegateID, List, Index)
  local Widget = List:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_Settlement:InitBPData()
  self.BattlePassID = 1001
  self.BPParams = self.BattlePassModule:GetBattlePassUpdateParam(self.BattlePassID)
  if not self.BPParams then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement : InitBPData self.BPParams is nil")
    return
  end
  self.NowLevel = self.BPParams.PrevLevel
  self.NowPercent = self:ComputePercent(self.NowLevel, self.BPParams.PrevExp)
  self.TargetLevel = self.BPParams.NewLevel
  self.TargetPercent = self:ComputePercent(self.TargetLevel, self.BPParams.NewExp)
  self:SetWidgetLuaBindingValue("Text_BattleOrder_LV_Text", self.NowLevel)
  if self.BPParams.bIsBattlePassLevelMax and 0 == self.BPParams.GainedExp then
    self.IsBattlePassLevelMax = true
    self.WidgetBinding.SizeBox_Points_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.SizeBox_Points_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingLocalizedText("Text_AddNumber_Text", 1910000036, nil, self.BPParams.GainedExp)
  self:SetOldProgress()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BW_WPUI_Settlement:OnCoreTick(DeltaTime)
  self.BPTimer:TickEvent(DeltaTime)
end

function c_UMG_BW_WPUI_Settlement:UpdateExp()
  self.NowPercent = self.NowPercent + 0.02
  local bIsReach = self:ComputeReachTarget()
  if bIsReach then
    self.BPTimer:Reset()
    self.BPTimer:UnBind()
  else
    if self.NowPercent >= 1 then
      self.NowPercent = self.NowPercent - 1
      self.NowLevel = self.NowLevel + 1
      self.WidgetBP:StopAnimation(self.WidgetBP.Up)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Up)
      self:SetWidgetLuaBindingValue("Text_BattleOrder_LV_Text", self.NowLevel)
    end
    local bIsReach_UP = self:ComputeReachTarget()
    if bIsReach_UP then
      self.BPTimer:Reset()
      self.BPTimer:UnBind()
    end
  end
  self:SetOldProgress()
end

function c_UMG_BW_WPUI_Settlement:ComputePercent(Level, InExp)
  local BattlePassTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if BattlePassTable then
    for k, Info in pairs(BattlePassTable) do
      if Info.BP == self.BattlePassID and Info.Level == Level + 1 then
        return InExp / Info.ExpNeed
      end
    end
  end
  return 1
end

function c_UMG_BW_WPUI_Settlement:SetOldProgress()
  self.WidgetBP.img_Progress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local Material = self.WidgetBP.img_Progress:GetDynamicMaterial()
  Material:SetScalarParameterValue("Percent", self.NowPercent)
end

function c_UMG_BW_WPUI_Settlement:SetNewProgress()
  self:SetWidgetLuaBindingValue("Text_BattleOrder_LV_Text", self.BPParams.NewLevel)
end

function c_UMG_BW_WPUI_Settlement:ComputeReachTarget()
  if self.NowLevel >= self.TargetLevel and self.NowPercent >= self.TargetPercent then
    self.NowLevel = self.TargetLevel
    self.NowPercent = self.TargetPercent
    return true
  end
  return false
end

function c_UMG_BW_WPUI_Settlement:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIUtil.ScrollBoxNavigationHappened(self.WidgetBP.ScrollBox_Main, UIInputEvent.AxisValue)
    end
    return true
  end
  return true
end

function c_UMG_BW_WPUI_Settlement:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
    self:SetWidgetLuaBindingValue("Vis_Handle", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Vis_NotHandle", UE.ESlateVisibility.Collapsed)
    self:Frous2FirstItem()
  else
    self:SetWidgetLuaBindingValue("Vis_Handle", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_NotHandle", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BW_WPUI_Settlement:Frous2FirstItem()
  local FrousName = self:CheckFrousList()
  if 0 == FrousName then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Backdrop_img, nil, false)
  elseif 1 == FrousName then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Blessing.UniFallView, 0, false)
  elseif 2 == FrousName then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Bond.UniFallView, 0, false)
  elseif 3 == FrousName then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Relics.UniFallView, 0, false)
  elseif 4 == FrousName then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_SC.UniFallView, 0, false)
  end
end

function c_UMG_BW_WPUI_Settlement:CheckFrousList()
  local numTable = {
    self.BlessingTable and #self.BlessingTable or 0,
    self.BondTable and #self.BondTable or 0,
    self.RelicTable and #self.RelicTable or 0,
    self.CreatureTable and #self.CreatureTable or 0
  }
  for k, v in pairs(numTable) do
    if v > 0 then
      return k
    end
  end
  return "None"
end

function c_UMG_BW_WPUI_Settlement:InitCharacterList()
  self.CharacterInfoList = self.SettlementUISystem:GetCharacterInfoList()
  if not self.WidgetBP.List_Team then
    return
  end
  local Len = #self.CharacterInfoList
  for index = 4, Len, -1 do
    local Widget = self.WidgetBP.List_Team["HilbertTeamAdd_" .. tostring(index)]
    if Widget then
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  for index, CharacterInfo in pairs(self.CharacterInfoList) do
    local Widget = self.WidgetBP.List_Team["HilbertTeamAdd_" .. tostring(index)]
    if Widget then
      Widget.Wgs_Add:SetActiveWidgetIndex(1)
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if 1 == index then
        Widget:SetStatus_Static(true)
      else
        Widget:SetStatus_Static(false)
      end
      local CharacterID = CharacterInfo.ID
      local RareType = CharacterInfo.RareType
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(CharacterID)
      if RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
        Widget.WidgetSwitcher_Quality:SetActiveWidgetIndex(0)
      elseif RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
        Widget.WidgetSwitcher_Quality:SetActiveWidgetIndex(1)
      end
      self.IconLoad:LoadIcon(HeadIconPath, self, self.OnLoadedHeadIcon, Widget.Img_Avatar)
    end
  end
end

function c_UMG_BW_WPUI_Settlement:InitGemList()
  local GemInfoList = self.SettlementUISystem:GetGemInfoList()
  self.GemInfoList = self.SettlementUISystem:SortGemInfo(GemInfoList)
  self.GemControllerMap = {}
  if self.GemInfoList and #self.GemInfoList > 0 then
    self.WidgetBinding.List_Gem_UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.List_Gem.UniFallView:BP_ResetItems(#self.GemInfoList)
    self.WidgetBinding.List_Gem_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = #self.GemInfoList
  end
end

function c_UMG_BW_WPUI_Settlement:OnEntryInitialized_Gem(DelegateID, Index, Widget)
  Index = Index + 1
  if not self.GemInfoList or not self.GemInfoList[Index] then
    return
  end
  local GemID = self.GemInfoList[Index].ID
  local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_GemItem", Widget, GemID)
  if EntryController then
    self.GemControllerMap[Index] = EntryController
    EntryController:BindClickEvent(self, self.OnGemItemClicked, Index, Widget)
  end
end

function c_UMG_BW_WPUI_Settlement:OnEntryReleased_Gem(DelegateID, Index, Widget)
  Index = Index + 1
  local GemSlotController = self.GemControllerMap[Index]
  if GemSlotController then
    GemSlotController:UnBindClickedEvent()
    GemSlotController:Release()
    self.GemControllerMap[Index] = nil
  end
end

function c_UMG_BW_WPUI_Settlement:InitBlessingList()
  self.BlessingInfoList = self.SettlementUISystem:SortBless(self.SettlementInfo.Resource.BlessIDs)
  self.BlessingControllerMap = {}
  if self.BlessingInfoList and #self.BlessingInfoList > 0 then
    self.WidgetBinding.List_Blessing_UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.List_Blessing.UniFallView:BP_ResetItems(#self.BlessingInfoList)
    self.WidgetBinding.List_Blessing_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = #self.BlessingInfoList
  end
end

function c_UMG_BW_WPUI_Settlement:OnEntryInitialized_Blessing(DelegateID, Index, Widget)
  Index = Index + 1
  if not self.BlessingInfoList or not self.BlessingInfoList[Index] then
    return
  end
  local BlessingID = self.BlessingInfoList[Index]
  local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_BlessItem", Widget, BlessingID)
  if EntryController then
    self.BlessingControllerMap[Index] = EntryController
    EntryController:BindClickEvent(self, self.OnBlessingClick, Index, Widget)
  end
end

function c_UMG_BW_WPUI_Settlement:OnEntryReleased_Blessing(DelegateID, Index, Widget)
  Index = Index + 1
  local BlessingSlotController = self.BlessingControllerMap[Index]
  if BlessingSlotController then
    BlessingSlotController:UnBindClickedEvent()
    BlessingSlotController:Release()
    self.BlessingControllerMap[Index] = nil
  end
end

function c_UMG_BW_WPUI_Settlement:InitRelicsList()
  self.RelicTable = self.SettlementUISystem:SortRelic(self.SettlementInfo.Resource.RelicIDs)
  self.RelicsControllerMap = {}
  if self.RelicTable and #self.RelicTable > 0 then
    self.WidgetBinding.List_Relics_UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.List_Relics.UniFallView:BP_ResetItems(#self.RelicTable)
    self.WidgetBinding.List_Relics_UMG_BW_WPUI_Settlement_Entry_Title_Text_Number_Text = #self.RelicTable
  end
end

function c_UMG_BW_WPUI_Settlement:OnEntryInitialized_Relics(DelegateID, Index, Widget)
  Index = Index + 1
  if not self.RelicTable or not self.RelicTable[Index] then
    return
  end
  local RelicsID = self.RelicTable[Index]
  local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_RelicItem", Widget, RelicsID)
  if EntryController then
    self.RelicsControllerMap[Index] = EntryController
    EntryController:BindClickEvent(self, self.OnRelicClick, Index, Widget)
  end
end

function c_UMG_BW_WPUI_Settlement:OnEntryReleased_Relics(DelegateID, Index, Widget)
  Index = Index + 1
  local EntryController = self.RelicsControllerMap[Index]
  if EntryController then
    EntryController:UnBindClickedEvent()
    EntryController:Release()
    self.RelicsControllerMap[Index] = nil
  end
end

function c_UMG_BW_WPUI_Settlement:OnGemItemClicked(Index, Widget)
  local GemInfo = self.GemInfoList[Index]
  if GemInfo then
    self.WPSettlementModule:ShowGemTips(Widget, GemInfo.ID, GemInfo.Level)
  end
end

function c_UMG_BW_WPUI_Settlement:InitTalentPoint()
  local TalentPointInfo = self.SettlementUISystem:GetTalentPointInfo()
  if TalentPointInfo then
    local Count = TalentPointInfo.Count
    if self.SettlementInfo.bIsTalentPointMax and 0 == Count then
      self.IsTalentPointMax = true
      self.WidgetBinding.SizeBox_Vip_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.SizeBox_Vip_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
    self:SetWidgetLuaBindingLocalizedText("Text_VipNumber_Text", 1910000036, nil, Count)
  end
end

function c_UMG_BW_WPUI_Settlement:InitProgressText()
  local RouteID = self.SettlementInfo.RouteID or 1001
  local CurProgress = self.SettlementInfo.FinishStep
  local MaxProgress = 0
  local P_WantedPosterProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  if not P_WantedPosterProcessTable then
    return
  end
  local CurMaxStepInfo = {StepCount = -1, StepType = 1}
  for _, Config in pairs(P_WantedPosterProcessTable) do
    if Config.RouteID == RouteID and Config.StepCount and CurMaxStepInfo.StepCount < Config.StepCount then
      CurMaxStepInfo.StepCount = Config.StepCount
      CurMaxStepInfo.StepType = Config.StepType
    end
  end
  if 2 == CurMaxStepInfo.StepType then
    MaxProgress = CurMaxStepInfo.StepCount - 1
  else
    MaxProgress = CurMaxStepInfo.StepCount
  end
  if 2 == CurMaxStepInfo.StepType and CurProgress > MaxProgress then
    self:SetWidgetLuaBindingLocalizedText("Text_ProgressNum_Text", 1910000204, nil, tostring(CurProgress) .. "/")
  else
    local ProgressText = string.format("%s/%s", tostring(CurProgress), tostring(MaxProgress))
    self:SetWidgetLuaBindingValue("Text_ProgressNum_Text", ProgressText)
  end
end

function c_UMG_BW_WPUI_Settlement:OnLoadedHeadIcon(Texture, Image)
  if not Texture or not Image then
    return
  end
  local ImgWidgetM = Image:GetDynamicMaterial()
  if ImgWidgetM then
    ImgWidgetM:SetTextureParameterValue("BaseTexture", Texture)
  end
end

function c_UMG_BW_WPUI_Settlement:OnLoadedTexture(Texture, Image)
  if not Texture or not Image then
    return
  end
  Image:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Settlement:BindEvent_Btn_Again_ButtonClickedEvent()
  self.SettlementUISystem:SelectReChallenge()
end

function c_UMG_BW_WPUI_Settlement:RefreshTeamInfo()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.TestTeamController = PlatformUIModule:GetWidgetController("WantedPoster_TeamInfo", self.WidgetBP.TeamInfo)
  local InitTeamGemData = self.SettlementInfo.Character_Gem_Data
  local EntryID = self.SettlementInfo.EntryID
  self.TestTeamController:InitTeamInfo(self.SettlementInfo.CharacterInstIDs, InitTeamGemData, EntryID)
end

function c_UMG_BW_WPUI_Settlement:BindEvent_List_Gem_Btn_GamepadFocus_OnClicked()
  self.WidgetBP.ScrollBox_Main:SPScrollWidgetIntoView(self.WidgetBP.List_Gem, true, UE.EDescendantScrollDestination.Center, 0)
end

function c_UMG_BW_WPUI_Settlement:BindEvent_List_Blessing_Btn_GamepadFocus_OnClicked()
  self.WidgetBP.ScrollBox_Main:SPScrollWidgetIntoView(self.WidgetBP.List_Blessing, true, UE.EDescendantScrollDestination.Center, 0)
end

function c_UMG_BW_WPUI_Settlement:BindEvent_List_Bond_Btn_GamepadFocus_OnClicked()
  self.WidgetBP.ScrollBox_Main:SPScrollWidgetIntoView(self.WidgetBP.List_Bond, true, UE.EDescendantScrollDestination.Center, 0)
end

function c_UMG_BW_WPUI_Settlement:BindEvent_List_Relics_Btn_GamepadFocus_OnClicked()
  self.WidgetBP.ScrollBox_Main:SPScrollWidgetIntoView(self.WidgetBP.List_Relics, true, UE.EDescendantScrollDestination.Center, 0)
end

function c_UMG_BW_WPUI_Settlement:BindEvent_List_SC_Btn_GamepadFocus_OnClicked()
  self.WidgetBP.ScrollBox_Main:SPScrollWidgetIntoView(self.WidgetBP.List_SC, true, UE.EDescendantScrollDestination.Center, 0)
end

return c_UMG_BW_WPUI_Settlement
