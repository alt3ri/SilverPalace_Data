local c_UMG_WP_HilbertActivatorBag_V3 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TeamAddViceControllerPath = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/WantedPosterTeamPreviewInfo/lt_CSM_WPUI_TeamAdd_Vice"
local TabSwitchIconPaths = {
  "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Catalysis.T_RogueCheck_Icon_Catalysis",
  "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Reception.T_RogueCheck_Icon_Reception",
  "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Souvenir.T_RogueCheck_Icon_Souvenir",
  "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_CharacterDetails.T_RogueCheck_Icon_CharacterDetails"
}
local TabType = {
  Activator = 0,
  Blessing = 1,
  Relic = 2,
  Team = 3
}
local NavigationContextIdBySwitcherIndex = {
  [0] = 0,
  [1] = 2,
  [2] = 1,
  [3] = 3
}
local ActivatorCountRow = 15
local ActivatorCountColumn = 7

function c_UMG_WP_HilbertActivatorBag_V3:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_DragHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bg_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_Switch_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_Switch_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_2_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_4_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActivatorCard_Bottom_Btn_Light_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Current_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Sum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Secondary_TabSwitch_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Secondary_TabSwitch_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Secondary_TabSwitch_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Secondary_TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Top_Btn_Light_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActivatorCard_Top_Btn_Dark_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActivatorCard_Top_Btn_Dark_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamAdd_Main_Text_Character_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamAdd_Main_TeamAdd_Details_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamAdd_Main_TeamAdd_Details_Text_LevelNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamAdd_Main_Key_Check_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamAdd_Main_Text_Empty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReactorWidget_WidgetSwitcher_NumberSate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReactorWidget_WidgetSwitcher_NumberSate_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.UISystem = self:GetSubModuleSystem("HilbertActivatorBagSystem")
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: HilbertActivatorBagSystem is nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: PlayerDetailDataModule is nil")
    return
  end
  self.BlessingModule = self:GetOtherSubModule("Blessing")
  if not self.BlessingModule then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: BlessingModule is nil")
  end
  self.RelicModule = self:GetOtherSubModule("Relic")
  if not self.RelicModule then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: RelicModule is nil")
  end
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not self.PlatformUIModule then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: PlatformUIModule is nil")
  end
  self.RefreshGemDataHandle = self.UISystem.OnEventRefreshGemData:Register(self, self.OnRefreshGemData)
  self.ClearSelectedHandle = self.UISystem.OnEventClearSelectedData:Register(self, self.OnClearSelected)
  self.GemAutoStateHandle = self.UISystem:RegisterGemAutoEquipOffDataDelegate(self, self.OnRefreshGemAutoState)
  self.ActivatorListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Unifall_Activator.BP_OnEntryInitialized, self, self.OnActivatorListInitialized)
  self.ActivatorListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Unifall_Activator.BP_OnEntryReleased, self, self.OnActivatorListReleased)
  self.CommonTop = self.ViewModel:GetWidgetLuaObject("UMG_Common_Top")
  if self.CommonTop ~= nil then
    self.CommonTop:BindCloseBtnClick(self, self.TryExitView)
  end
  self.AC_TopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ActivatorCard_Top)
  self.AC_BottomController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ActivatorCard_Bottom)
  self.AC_TopController:SetDisableDetailPromptOverlayShowAndCheck(true)
  self.AC_BottomController:SetDisableDetailPromptOverlayShowAndCheck(true)
  self.btnActivatorListBinds = {}
  self.IsNotAutoSetState = false
  self.FocusBag = false
  self.ActivatorCardTopIsShow = false
  self.ActivatorCardBottomIsShow = false
  self.TeamAddViceHandleList = {}
  self.BindTeamRareDelegateMap = {}
  self.BindTagDelegateMap = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitBuildList()
  self:InitTabSwitch()
  self:InitReactorWidget()
  self:InitButtonsEvent()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnUnInitialize()
  self:UnbindDragDelegate()
  self:ReleaseBuildList()
  self:ClearTeamAddViceHandle()
  self:ClearTeamRareDelegates()
  if self.UISystem then
    if self.RefreshGemDataHandle then
      self.UISystem.OnEventRefreshGemData:UnRegister(self.RefreshGemDataHandle)
      self.RefreshGemDataHandle = nil
    end
    if self.ClearSelectedHandle then
      self.UISystem.OnEventClearSelectedData:UnRegister(self.ClearSelectedHandle)
      self.ClearSelectedHandle = nil
    end
    if self.GemAutoStateHandle then
      self.UISystem:UnRegisterGemAutoEquipOffDataDelegate(self.GemAutoStateHandle)
      self.GemAutoStateHandle = nil
    end
  end
  if self.ActivatorListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ActivatorListHandle)
    self.ActivatorListHandle = nil
  end
  if self.ActivatorListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ActivatorListReleasedHandle)
    self.ActivatorListReleasedHandle = nil
  end
  self:UnRegisterTabSwitchEvents()
  for _, BindEvents in pairs(self.btnActivatorListBinds or {}) do
    if BindEvents.Clicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindEvents.Clicked)
    end
    if BindEvents.Pressed then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindEvents.Pressed)
    end
  end
  self.btnActivatorListBinds = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.ReactorProgressBarMaterial = nil
end

function c_UMG_WP_HilbertActivatorBag_V3:OnShow()
  if not self.UISystem or not self.PlayerDetailDataModule then
    return
  end
  if 1 == self.UISystem.BagType then
    self:BindDragDelegate()
  end
  self:InitStaticTrans()
  self:RefreshReactorInfo()
  self:InitTeamInfo()
  self:InitBagInfo()
  self:RefreshActivatorCard()
  self:RefreshGemAutoState()
  self:SwitchTab(self.UISystem.OpenTabType or TabType.Activator)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnHidden()
  self:CancelCurrentDrag()
  self:UnbindDragDelegate()
  self:ClearTeamAddViceHandle()
  self:ClearTeamRareDelegates()
  if self.WidgetBP and self.WidgetBP.Unifall_Activator then
    self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(true)
  end
  self:SetWidgetLuaBindingValue("ActivatorCard_Top_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ActivatorCard_Bottom_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Bg_Mask_Visibility", UE.ESlateVisibility.Collapsed)
  self.ActivatorCardTopIsShow = false
  self.ActivatorCardBottomIsShow = false
end

function c_UMG_WP_HilbertActivatorBag_V3:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Label_Text_Title_Text", 1910000184)
  self:SetWidgetLuaBindingLocalizedText("Secondary_TabSwitch_Txt_Title_Text", 1910000236)
  self:SetWidgetLuaBindingLocalizedText("Secondary_TabSwitch_Txt_Title_R_Text", 1910000237)
  self:SetWidgetLuaBindingLocalizedText("Avatar_2_Text_Consume_Text", 1910000304)
  self:SetWidgetLuaBindingLocalizedText("Avatar_3_Text_Consume_Text", 1910000304)
  self:SetWidgetLuaBindingLocalizedText("Avatar_4_Text_Consume_Text", 1910000304)
  self:SetWidgetLuaBindingLocalizedText("Secondary_TabSwitch_Key_L_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("TeamAdd_Main_Key_Check_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Tab_Switch_Key_L_WBPText", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("Tab_Switch_Key_R_WBPText", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("ActivatorCard_Top_Btn_Dark_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("ActivatorCard_Bottom_Btn_Light_Key_Console_WBPText", 1000001004)
end

function c_UMG_WP_HilbertActivatorBag_V3:TryExitView()
  self.UISystem:ClearActivatorCard()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:TryExitView()
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_Btn_Close_Bg_OnClicked()
  self:TryExitView()
end

function c_UMG_WP_HilbertActivatorBag_V3:InitTabSwitch()
  local TabSwitch = self.WidgetBP and self.WidgetBP.Tab_Switch
  local TabList = TabSwitch and TabSwitch.List_Tab
  if not TabList then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: Tab_Switch.List_Tab is nil")
    return
  end
  self:UnRegisterTabSwitchEvents()
  self.TabSwitchItems = {}
  self.TabSwitchClickHandles = {}
  self.CurrentTabType = TabType.Activator
  self.TabSwitchItemGeneratedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TabList.BP_OnItemGenerated, self, self.OnTabSwitchItemGenerated)
  self.TabSwitchItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TabList.BP_OnItemReleased, self, self.OnTabSwitchItemReleased)
  TabList:SetItemsNum(0)
  TabList:SetItemsNum(#TabSwitchIconPaths)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnTabSwitchItemGenerated(DelegateID, Index, Widget)
  if nil == Index or not Widget then
    return
  end
  local LuaIndex = Index + 1
  local IconPath = TabSwitchIconPaths[LuaIndex]
  if not IconPath then
    return
  end
  self.TabSwitchItems[LuaIndex] = Widget
  Widget:WBPSetSelect(Index == self.CurrentTabType)
  Widget:NativeSetIcon(nil)
  if Widget.Txt_Title then
    Widget.Txt_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Widget.SizeBox_Icon then
    Widget.SizeBox_Icon:SetVisibility(UE.ESlateVisibility.Visible)
  end
  if self.IconLoader then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadTabSwitchIcon, LuaIndex, Widget, IconPath)
  end
  self:UnRegisterTabSwitchClickEvent(Widget)
  self.TabSwitchClickHandles[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabSwitchClicked, Index)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnTabSwitchItemReleased(DelegateID, Index, Widget)
  if nil == Index then
    return
  end
  local LuaIndex = Index + 1
  self:UnRegisterTabSwitchClickEvent(Widget)
  if self.TabSwitchItems and self.TabSwitchItems[LuaIndex] == Widget then
    self.TabSwitchItems[LuaIndex] = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnTabSwitchClicked(DelegateID, TabIndex)
  self:SwitchTab(TabIndex)
end

function c_UMG_WP_HilbertActivatorBag_V3:SwitchTab(TabIndex)
  if TabIndex < TabType.Activator or TabIndex > TabType.Team then
    return
  end
  if TabIndex == TabType.Blessing and not self.BlessingModule then
    return
  end
  if TabIndex == TabType.Relic and not self.RelicModule then
    return
  end
  local PreviousTabType = self.CurrentTabType
  self.CurrentTabType = TabIndex
  if PreviousTabType ~= TabIndex then
    local PreviousWidget = self.TabSwitchItems and self.TabSwitchItems[PreviousTabType + 1]
    if PreviousWidget then
      PreviousWidget:WBPSetSelect(false)
    end
    local CurrentWidget = self.TabSwitchItems and self.TabSwitchItems[TabIndex + 1]
    if CurrentWidget then
      CurrentWidget:WBPSetSelect(true)
    end
  end
  if TabIndex == TabType.Activator then
    self:SetActiveSwitcherIndex(0)
  elseif TabIndex == TabType.Blessing then
    self:RefreshBuildList(TabType.Blessing)
  elseif TabIndex == TabType.Relic then
    self:RefreshBuildList(TabType.Relic)
  elseif TabIndex == TabType.Team then
    self:RefreshTeamPreview()
    self:SetActiveSwitcherIndex(1)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnLoadTabSwitchIcon(Texture, Index, Widget, RequestedPath)
  if not Texture or TabSwitchIconPaths[Index] ~= RequestedPath then
    return
  end
  if self.TabSwitchItems and self.TabSwitchItems[Index] == Widget then
    Widget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:UnRegisterTabSwitchClickEvent(Widget)
  if self.TabSwitchClickHandles and self.TabSwitchClickHandles[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabSwitchClickHandles[Widget])
    self.TabSwitchClickHandles[Widget] = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:UnRegisterAllTabSwitchClickEvents()
  for Widget, _ in pairs(self.TabSwitchClickHandles or {}) do
    self:UnRegisterTabSwitchClickEvent(Widget)
  end
  self.TabSwitchClickHandles = {}
end

function c_UMG_WP_HilbertActivatorBag_V3:UnRegisterTabSwitchEvents()
  self:UnRegisterAllTabSwitchClickEvents()
  if self.TabSwitchItemGeneratedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabSwitchItemGeneratedHandle)
    self.TabSwitchItemGeneratedHandle = nil
  end
  if self.TabSwitchItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabSwitchItemReleasedHandle)
    self.TabSwitchItemReleasedHandle = nil
  end
  self.TabSwitchItems = {}
end

function c_UMG_WP_HilbertActivatorBag_V3:SetActiveSwitcherIndex(Index)
  if self.WidgetBP and self.WidgetBP.WidgetSwitcher_State then
    self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(Index)
    local ContextId = NavigationContextIdBySwitcherIndex[Index]
    if nil ~= ContextId then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, true)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:InitReactorWidget()
  local ReactorWidget = self.WidgetBP.ReactorWidget
  if ReactorWidget then
    self.ReactorProgressBarMaterial = ReactorWidget.Img_ProgressBar:GetDynamicMaterial()
    ReactorWidget.Img_ProgressBar_Pre:SetVisibility(UE.ESlateVisibility.Collapsed)
    ReactorWidget.CanvasPanel_Bg_Pc:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:RefreshReactorInfo()
  local ReactorSystem = self:GetOtherSubModule("CommonUISubModule"):GetSubModuleSystem("ReactorSystem")
  local CurValue, MaxValue = ReactorSystem:OnGetReactorCurSumValue()
  self:SetWidgetLuaBindingValue("Text_Current_Text", math.floor(CurValue))
  self:SetWidgetLuaBindingValue("Text_Sum_Text", table.concat({
    "/",
    math.floor(MaxValue)
  }))
  local ProgressPercent = MaxValue > 0 and CurValue / MaxValue or 0
  if self.ReactorProgressBarMaterial then
    self.ReactorProgressBarMaterial:SetScalarParameterValue("LiquidHeight", ProgressPercent)
  end
  local CurSkillTimes = -1
  if MaxValue <= CurValue then
    CurSkillTimes = 1
  elseif MaxValue <= CurValue * 2 then
    CurSkillTimes = 0
  end
  if CurSkillTimes < 0 then
    self:SetWidgetLuaBindingValue("ReactorWidget_WidgetSwitcher_NumberSate_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("ReactorWidget_WidgetSwitcher_NumberSate_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ReactorWidget_WidgetSwitcher_NumberSate_ActiveWidgetIndex", CurSkillTimes)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:InitButtonsEvent()
  local CharacterCount, SlotCount = 4, 3
  for CharacterIndex = 1, CharacterCount do
    for SlotIndex = 1, SlotCount do
      self[table.concat({
        "BindEvent_Slot_",
        CharacterIndex,
        "_",
        SlotIndex,
        "_Btn_ClickArea_OnClicked"
      })] = function()
        self:OnClickedCharacterSlot(CharacterIndex, SlotIndex)
      end
      self[table.concat({
        "BindEvent_Slot_",
        CharacterIndex,
        "_",
        SlotIndex,
        "_Btn_ClickArea_OnPressed"
      })] = function()
        self:OnPressedCharacterSlot(CharacterIndex, SlotIndex)
      end
      self[table.concat({
        "BindEvent_Slot_",
        CharacterIndex,
        "_",
        SlotIndex,
        "_Btn_ClickArea_OnHovered"
      })] = function()
        self:OnHoveredCharacterSlot(CharacterIndex, SlotIndex)
      end
      self[table.concat({
        "BindEvent_Slot_",
        CharacterIndex,
        "_",
        SlotIndex,
        "_Btn_ClickArea_OnUnhovered"
      })] = function()
        self:OnUnhoveredCharacterSlot(CharacterIndex, SlotIndex)
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:BindDragDelegate()
  self:UnbindDragDelegate()
  self.DelegateHandle_OnDragStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragStart, self, self.OnDragStart)
  self.DelegateHandle_OnDragEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragEnd, self, self.OnDragEnd)
  self.DelegateHandle_OnDragJudgeFail = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragJudgeFail, self, self.OnDragJudgeFail)
end

function c_UMG_WP_HilbertActivatorBag_V3:UnbindDragDelegate()
  if self.DelegateHandle_OnDragStart then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragStart)
    self.DelegateHandle_OnDragStart = nil
  end
  if self.DelegateHandle_OnDragEnd then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragEnd)
    self.DelegateHandle_OnDragEnd = nil
  end
  if self.DelegateHandle_OnDragJudgeFail then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragJudgeFail)
    self.DelegateHandle_OnDragJudgeFail = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:InitTeamInfo()
  local CurTeamList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not CurTeamList or 0 == _SP.SPUtil.CountTableNum(CurTeamList) then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3:InitTeamInfo current team is empty")
    for CharacterIndex = 1, 4 do
      self:SetCharacterSlotState(CharacterIndex, false)
      if CharacterIndex > 1 then
        self:SetWidgetLuaBindingValue(table.concat({
          "Avatar_",
          CharacterIndex,
          "_Visibility"
        }), UE.ESlateVisibility.Collapsed)
      end
    end
    return
  end
  local bEditable = 1 == self.UISystem.BagType
  self:SetWidgetLuaBindingValue("Secondary_TabSwitch_Visibility", bEditable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local MainRoleID = CurTeamList[1]
  local bShowMain = nil ~= MainRoleID and 0 ~= MainRoleID
  if bShowMain then
    local CharacterBaseInfo = self.PlayerDetailDataModule:GetCharacterData(MainRoleID)
    local HeadIconPath = CharacterBaseInfo and CharacterBaseInfo:GetTeamHeadIcon() or nil
    if HeadIconPath then
      self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, self.WidgetBP.HeadItem.Image_HeadIcon, "BaseTexture")
      self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, self.WidgetBP.HeadItem.Image_Select_HeadIcon, "BaseTexture")
    end
    self.WidgetBP.HeadItem.HealthBar:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:SetCharacterSlotState(1, bShowMain)
  for CharacterIndex = 2, 4 do
    local RoleID = CurTeamList[CharacterIndex]
    local CharacterBaseInfo = RoleID and 0 ~= RoleID and self.PlayerDetailDataModule:GetCharacterData(RoleID) or nil
    local bShowCharacter = nil ~= CharacterBaseInfo
    if bShowCharacter then
      local HeadWidget = self.WidgetBP["Avatar_" .. CharacterIndex]
      local HeadIconPath = CharacterBaseInfo and CharacterBaseInfo:GetTeamHeadIcon() or nil
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, HeadWidget.Img_Head, "BaseTexture")
      end
      self:SetCharacterHeadState(CharacterIndex)
    end
    self:SetWidgetLuaBindingValue(table.concat({
      "Avatar_",
      CharacterIndex,
      "_Visibility"
    }), bShowCharacter and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetCharacterSlotState(CharacterIndex, bShowCharacter)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:SetCharacterHeadState(CharacterIndex)
  local CostInfo = self.UISystem:GetCharacterActivatorCostByIndex(CharacterIndex)
  if CostInfo then
    self:SetWidgetLuaBindingValue(table.concat({
      "Avatar_",
      CharacterIndex,
      "_Text_Cost_Text"
    }), CostInfo.BaseCost + CostInfo.GemCost)
  end
  self:SetWidgetLuaBindingValue(table.concat({
    "Avatar_",
    CharacterIndex,
    "_Panel_Cost_Visibility"
  }), UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_HilbertActivatorBag_V3:SetCharacterSlotState(CharacterIndex, bShow)
  local CharacterSlotLimit = math.min(self.UISystem.GemLimit[CharacterIndex] or 0, 3)
  for SlotIndex = 1, 3 do
    local BindingPrefix = table.concat({
      "Slot_",
      CharacterIndex,
      "_",
      SlotIndex
    })
    local bShowSlot = bShow and SlotIndex <= CharacterSlotLimit
    self:SetWidgetLuaBindingValue(BindingPrefix .. "_Visibility", bShowSlot and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if bShowSlot then
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_Sw_Bg_ActiveWidgetIndex", 1 == CharacterIndex and 0 or 1)
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_Img_Selected_Visibility", self.UISystem.curTeamCharacterIndex == CharacterIndex and self.UISystem.curTeamGemSlot == SlotIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_Image_Mask_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_Cp_Close_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_VXCanGet_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_VXGet_Visibility", UE.ESlateVisibility.Collapsed)
      local GemID = self.UISystem:GetCharacterSlotGemID(CharacterIndex, SlotIndex)
      local GemInfo = 0 ~= GemID and self.UISystem:GetGemInfoByID(GemID) or nil
      local SlotWidget = self.WidgetBP[BindingPrefix]
      local BackgroundColor = SlotWidget.BgColor[0 ~= GemID and 1 or 2]
      SlotWidget.Img_Oneself_Bg:SetColorAndOpacity(BackgroundColor)
      SlotWidget.Img_Teammate_BG:SetColorAndOpacity(BackgroundColor)
      self:SetWidgetLuaBindingValue(BindingPrefix .. "_Img_Activator_Visibility", GemInfo and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      if GemInfo then
        self.IconLoader:LoadIcon(GemInfo.GemIcon, self, self.OnLoadIcon, SlotWidget.Img_Activator)
        if self.UISystem:CheckNeedGetAnimSlot(CharacterIndex, SlotIndex) then
          self:SetWidgetLuaBindingValue(BindingPrefix .. "_VXGet_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
          SlotWidget:PlayAnimation(SlotWidget.Get_In)
        end
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:InitBagInfo()
  local SlotCount = #self.UISystem.BagIndex2GemID
  local MinSlotCount = ActivatorCountColumn * ActivatorCountRow
  SlotCount = SlotCount <= MinSlotCount and MinSlotCount or ((SlotCount - 1) // ActivatorCountColumn + 1) * ActivatorCountColumn
  self.WidgetBP.Unifall_Activator:BP_SetListItems(SlotCount)
  self.WidgetBP.Unifall_Activator:BP_SetSelectedItem(self.UISystem.curBagGemIndex)
end

function c_UMG_WP_HilbertActivatorBag_V3:SetActivatorCardVisibility(BindingName, CardController, bShow, StateName)
  local bWasShown = self[StateName]
  self:SetWidgetLuaBindingValue(BindingName, bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if bShow and not bWasShown then
    CardController:PlayAnimation("Preview_In", true)
  end
  self[StateName] = bShow
end

function c_UMG_WP_HilbertActivatorBag_V3:RefreshActivatorCard()
  local bSelectTop = 0 ~= self.UISystem.curTeamCharacterIndex and 0 ~= self.UISystem.curTeamGemSlot
  local bSelectBottom = 0 ~= self.UISystem.curBagGemIndex
  local TopGemID = bSelectTop and self.UISystem:GetCurCharacterSlotGemID() or 0
  local BottomGemID = bSelectBottom and self.UISystem:GetCurBagGemID() or 0
  self:SetActivatorCardVisibility("ActivatorCard_Top_Visibility", self.AC_TopController, 0 ~= TopGemID, "ActivatorCardTopIsShow")
  self:SetActivatorCardVisibility("ActivatorCard_Bottom_Visibility", self.AC_BottomController, 0 ~= BottomGemID, "ActivatorCardBottomIsShow")
  self:SetWidgetLuaBindingValue("Bg_Mask_Visibility", (0 ~= TopGemID or 0 ~= BottomGemID) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not self.AC_TopController or not self.AC_BottomController then
    return
  end
  local ButtonType = {
    None = 0,
    Embed = 1,
    Remove = 2,
    Replace = 3
  }
  local bEditable = 1 == self.UISystem.BagType
  if 0 ~= TopGemID then
    self.AC_TopController:SetGemData({
      GemID = TopGemID,
      ButtonType = bEditable and ButtonType.Remove or ButtonType.None,
      InBag = true
    })
    self.AC_TopController:ControlGemLinkBtnShow(true, true)
    if bEditable then
      self.AC_TopController:BindButtonClickEvent(self.UISystem, self.UISystem.DeleteCharacterSlotGem)
    else
      self.AC_TopController:UnBindButtonClickEvent()
    end
  end
  if 0 ~= BottomGemID then
    local BottomButtonType = ButtonType.None
    if bEditable and bSelectTop then
      BottomButtonType = 0 ~= TopGemID and ButtonType.Replace or ButtonType.Embed
    end
    self.AC_BottomController:SetGemData({
      GemID = BottomGemID,
      ButtonType = BottomButtonType,
      InBag = true
    })
    self.AC_BottomController:ControlGemLinkBtnShow(true, false)
    if BottomButtonType ~= ButtonType.None then
      self.AC_BottomController:BindButtonClickEvent(self.UISystem, self.UISystem.AddCharacterSlotGem)
    else
      self.AC_BottomController:UnBindButtonClickEvent()
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnActivatorListInitialized(DelegateID, Index, Widget)
  local BagIndex = Index + 1
  if not Widget then
    return
  end
  Widget.Img_Selected:SetVisibility(self.UISystem.curBagGemIndex == BagIndex and self.FocusBag and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Image_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  local GemID = self.UISystem:GetBagGemID(BagIndex)
  local GemData = GemID and self.UISystem:GetGemDataByBagIndex(BagIndex) or nil
  local GemInfo = GemData and self.UISystem:GetGemInfoByID(GemData.gem_id) or nil
  local BackgroundColor = Widget.BgColor[GemID and 1 or 2]
  Widget.Img_Oneself_Bg:SetColorAndOpacity(BackgroundColor)
  Widget.Img_Teammate_BG:SetColorAndOpacity(BackgroundColor)
  Widget.Img_Activator:SetVisibility(GemInfo and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if GemInfo then
    self.IconLoader:LoadIcon(GemInfo.GemIcon, self, self.OnListLoadIcon, self.WidgetBP.Unifall_Activator, BagIndex, "Img_Activator", GemID)
  end
  local OldBindEvents = self.btnActivatorListBinds[BagIndex]
  if OldBindEvents then
    if OldBindEvents.Clicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(OldBindEvents.Clicked)
    end
    if OldBindEvents.Pressed then
      _SP.DelegateEntry:UnRegisterCppDelegate(OldBindEvents.Pressed)
    end
  end
  self.btnActivatorListBinds[BagIndex] = {
    Clicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedActivatorList, BagIndex),
    Pressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, self.OnPressedActivatorList, BagIndex)
  }
end

function c_UMG_WP_HilbertActivatorBag_V3:OnActivatorListReleased(DelegateID, Index, Widget)
  local BagIndex = Index + 1
  local BindEvents = self.btnActivatorListBinds[BagIndex]
  if not BindEvents then
    return
  end
  if BindEvents.Clicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindEvents.Clicked)
  end
  if BindEvents.Pressed then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindEvents.Pressed)
  end
  self.btnActivatorListBinds[BagIndex] = nil
end

function c_UMG_WP_HilbertActivatorBag_V3:OnClickedActivatorList(DelegateID, BagIndex)
  local PreGemIndex, CurGemIndex = self.UISystem:SelectBagIndex(BagIndex)
  if 0 ~= PreGemIndex then
    self:SetActivatorListSelectedState(PreGemIndex, false)
  end
  if 0 ~= CurGemIndex then
    self:SetActivatorListSelectedState(CurGemIndex, true)
    self.WidgetBP.Unifall_Activator:BP_ScrollItemIntoView(CurGemIndex - 1)
  end
  if 2 == self.UISystem.BagType then
    local PreCharacterIndex, PreSlot = self.UISystem:SelectCharacterSlot(0, 0)
    if 0 ~= PreCharacterIndex and 0 ~= PreSlot then
      self:SetCharacterSlotSelectedState(PreCharacterIndex, PreSlot, false)
    end
  end
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnPressedActivatorList(DelegateID, BagIndex)
  if 1 ~= self.UISystem.BagType then
    return
  end
  local ChildWidget = self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(BagIndex - 1)
  local GemID = ChildWidget and self.UISystem:GetBagGemID(BagIndex) or 0
  local GemInfo = 0 ~= GemID and self.UISystem:GetGemInfoByID(GemID) or nil
  if not GemInfo then
    return
  end
  self:OnPressedDragWidget(GemInfo.GemIcon, UE.EDragDirection.X)
  self.UISystem:DragFromGemList(GemID)
end

function c_UMG_WP_HilbertActivatorBag_V3:SetActivatorListSelectedState(GemIndex, bSelected)
  local Widget = self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(GemIndex - 1)
  if Widget then
    Widget.Img_Selected:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:SetCharacterSlotSelectedState(CharacterIndex, SlotIndex, bSelected)
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    CharacterIndex,
    "_",
    SlotIndex
  })]
  if Widget then
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      CharacterIndex,
      "_",
      SlotIndex,
      "_Img_Selected_Visibility"
    }), bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnClickedCharacterSlot(CharacterIndex, SlotIndex)
  local PreCharacterIndex, PreSlot, CurCharacterIndex, CurGemSlot = self.UISystem:SelectCharacterSlot(CharacterIndex, SlotIndex)
  if 0 ~= PreCharacterIndex and 0 ~= PreSlot then
    self:SetCharacterSlotSelectedState(PreCharacterIndex, PreSlot, false)
  end
  if 0 ~= CurCharacterIndex and 0 ~= CurGemSlot then
    self:SetCharacterSlotSelectedState(CurCharacterIndex, CurGemSlot, true)
  end
  if 2 == self.UISystem.BagType then
    local PreGemIndex = self.UISystem:SelectBagIndex(0)
    if 0 ~= PreGemIndex then
      self:SetActivatorListSelectedState(PreGemIndex, false)
    end
  end
  if 2 == self.UISystem.CurInputDeviceType then
    self.UISystem:ClearBagGemSelected()
  end
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnPressedCharacterSlot(CharacterIndex, SlotIndex)
  if 1 ~= self.UISystem.BagType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    CharacterIndex,
    "_",
    SlotIndex
  })]
  local GemID = Widget and self.UISystem:GetCharacterSlotGemID(CharacterIndex, SlotIndex) or 0
  local GemInfo = 0 ~= GemID and self.UISystem:GetGemInfoByID(GemID) or nil
  if not GemInfo then
    return
  end
  self:OnPressedDragWidget(GemInfo.GemIcon, UE.EDragDirection.All)
  self.UISystem:DragFromCharacterList(GemID, CharacterIndex, SlotIndex)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnHoveredCharacterSlot(CharacterIndex, SlotIndex)
  if 1 ~= self.UISystem.BagType or not self.UISystem:IsInDragMode() then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    CharacterIndex,
    "_",
    SlotIndex
  })]
  if Widget then
    self.UISystem:DragToCharacterList(CharacterIndex, SlotIndex)
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      CharacterIndex,
      "_",
      SlotIndex,
      "_VXCanGet_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:PlayAnimation(Widget.CanGet_In)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnUnhoveredCharacterSlot(CharacterIndex, SlotIndex)
  if 1 ~= self.UISystem.BagType or not self.UISystem:IsInDragMode() then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    CharacterIndex,
    "_",
    SlotIndex
  })]
  if Widget then
    self.UISystem:ClearDragTo()
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      CharacterIndex,
      "_",
      SlotIndex,
      "_VXCanGet_Visibility"
    }), UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_Secondary_TabSwitch_Btn_ClickArea_OnClicked()
  self.UISystem:SetGemAutoEquip(not self.IsNotAutoSetState)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnRefreshGemData()
  self:InitTeamInfo()
  self:InitBagInfo()
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnClearSelected(bClearSlot)
  if bClearSlot then
    if 0 ~= self.UISystem.curTeamCharacterIndex and 0 ~= self.UISystem.curTeamGemSlot then
      self:SetCharacterSlotSelectedState(self.UISystem.curTeamCharacterIndex, self.UISystem.curTeamGemSlot, false)
      self.UISystem.curTeamCharacterIndex = 0
      self.UISystem.curTeamGemSlot = 0
    end
    self.FocusBag = false
    self:SetBagFocusState(false)
  end
  if 0 ~= self.UISystem.curBagGemIndex then
    self:SetActivatorListSelectedState(self.UISystem.curBagGemIndex, false)
    self.UISystem.curBagGemIndex = 0
  end
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V3:RefreshGemAutoState()
  self.IsNotAutoSetState = self.UISystem:GetGemAutoEquip() == true
  local TabSwitch = self.WidgetBP.Secondary_TabSwitch
  if self.IsNotAutoSetState then
    TabSwitch:PlayAnimationTimeRange(TabSwitch.Switch, TabSwitch.Switch:GetEndTime() - 0.02, 1, 1, UE.EUMGSequencePlayMode.Forward)
  else
    TabSwitch:PlayAnimationTimeRange(TabSwitch.Switch, TabSwitch.Switch:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnRefreshGemAutoState(bNotAuto)
  bNotAuto = true == bNotAuto
  if self.IsNotAutoSetState == bNotAuto then
    return
  end
  local TabSwitch = self.WidgetBP.Secondary_TabSwitch
  TabSwitch:PlayAnimation(TabSwitch.Switch, 0, 1, bNotAuto and UE.EUMGSequencePlayMode.Forward or UE.EUMGSequencePlayMode.Reverse)
  self.IsNotAutoSetState = bNotAuto
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_Btn_ChangeFocus_OnClicked()
  if 2 ~= self.UISystem.CurInputDeviceType then
    return
  end
  self.FocusBag = not self.FocusBag
  self:SetBagFocusState(self.FocusBag)
end

function c_UMG_WP_HilbertActivatorBag_V3:SetBagFocusState(bFocus)
  local CurTeamList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not CurTeamList or 0 == _SP.SPUtil.CountTableNum(CurTeamList) then
    return
  end
  for CharacterIndex = 1, 4 do
    if CurTeamList[CharacterIndex] and 0 ~= CurTeamList[CharacterIndex] then
      local CharacterSlotLimit = math.min(self.UISystem.GemLimit[CharacterIndex] or 0, 3)
      for SlotIndex = 1, CharacterSlotLimit do
        if self.UISystem.curTeamCharacterIndex ~= CharacterIndex or self.UISystem.curTeamGemSlot ~= SlotIndex then
          self.WidgetBP[table.concat({
            "Slot_",
            CharacterIndex,
            "_",
            SlotIndex
          })]:SetRenderOpacity(bFocus and 0.5 or 1)
        end
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:RefreshCanDragInSlot()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local CanDragInSlotTable = self.UISystem:GetCanDragInSlotTable()
  for CharacterIndex = 1, 4 do
    local CharacterSlotTable = CanDragInSlotTable[CharacterIndex] or {}
    local CharacterSlotLimit = math.min(self.UISystem.GemLimit[CharacterIndex] or 0, 3)
    for SlotIndex = 1, 3 do
      local bCanDragIn = SlotIndex <= CharacterSlotLimit and true == CharacterSlotTable[SlotIndex]
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        CharacterIndex,
        "_",
        SlotIndex,
        "_Img_Drag_Visibility"
      }), bCanDragIn and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnPressedDragWidget(GemIconPath, DragDirection)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local DragWidget = self.WidgetBP.DragRegion:GetDragInWidget()
  if not DragWidget then
    return
  end
  DragWidget.Sw_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  DragWidget.Img_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  DragWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(false)
  self.IconLoader:LoadIcon(GemIconPath, self, self.OnLoadIcon, DragWidget.Img_Activator)
  self.WidgetBP.DragRegion:SetDragDirection(DragDirection)
  self.WidgetBP.DragRegion:StartJudgeDrag()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnDragStart()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  self:SetDragHoverVisi(true)
  self:SetCurrentDragSourceIcon(false)
  self.UISystem:SetInDragMode(true)
  self.UISystem:CheckCanDragInSlot()
  self:RefreshCanDragInSlot()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnDragEnd()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(true)
  self:SetDragHoverVisi(false)
  local DragFrom = self.UISystem.DragFrom
  local DragGemID = self.UISystem.DragGemID
  local DragTo = self.UISystem.DragTo
  self.UISystem:DragInGem()
  if DragFrom then
    if not DragTo then
      self:SetDragFromIconInCharacterSlot(true, DragFrom.CharacterIndex, DragFrom.GemSlot)
    end
  else
    self:SetDragFromIconInBag(true, DragGemID)
  end
  self.UISystem:SetInDragMode(false)
  self.UISystem:ClearCanDragInSlot()
  self:RefreshCanDragInSlot()
end

function c_UMG_WP_HilbertActivatorBag_V3:OnDragJudgeFail()
  self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(true)
  self:CancelCurrentDrag()
end

function c_UMG_WP_HilbertActivatorBag_V3:SetCurrentDragSourceIcon(bShow)
  if not self.UISystem or not self.UISystem.DragGemID then
    return
  end
  local DragFrom = self.UISystem.DragFrom
  if DragFrom then
    self:SetDragFromIconInCharacterSlot(bShow, DragFrom.CharacterIndex, DragFrom.GemSlot)
  else
    self:SetDragFromIconInBag(bShow, self.UISystem.DragGemID)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:CancelCurrentDrag()
  if not self.UISystem or not self.UISystem.DragGemID then
    return
  end
  self:SetCurrentDragSourceIcon(true)
  self.UISystem:ClearDragTo()
  self.UISystem:DragInGem()
  self.UISystem:SetInDragMode(false)
  self.UISystem:ClearCanDragInSlot()
  self:RefreshCanDragInSlot()
  self:SetDragHoverVisi(false)
end

function c_UMG_WP_HilbertActivatorBag_V3:SetDragFromIconInCharacterSlot(bShow, CharacterIndex, SlotIndex)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    CharacterIndex,
    "_",
    SlotIndex
  })]
  if Widget then
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      CharacterIndex,
      "_",
      SlotIndex,
      "_Image_Mask_Visibility"
    }), bShow and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:SetDragFromIconInBag(bShow, GemID)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local bFound, BagIndex = self.UISystem:GetGemInBagIndexByGemID(GemID)
  local ChildWidget = bFound and self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(BagIndex - 1) or nil
  if ChildWidget then
    ChildWidget.Image_Mask:SetVisibility(bShow and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:SetDragHoverVisi(bVisible)
  if 1 ~= self.UISystem.BagType or 2 == self.UISystem.CurInputDeviceType then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_DragHover_Visibility", bVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_Btn_DragHover_OnHovered()
  if 1 ~= self.UISystem.BagType or 2 == self.UISystem.CurInputDeviceType or not self.UISystem:IsInDragMode() then
    return
  end
  self.UISystem:DragToGemList()
  local DragFrom = self.UISystem.DragFrom
  if DragFrom then
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      DragFrom.CharacterIndex,
      "_",
      DragFrom.GemSlot,
      "_Cp_Close_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_Btn_DragHover_OnUnhovered()
  if 1 ~= self.UISystem.BagType or 2 == self.UISystem.CurInputDeviceType or not self.UISystem:IsInDragMode() then
    return
  end
  self.UISystem:ClearDragTo()
  local DragFrom = self.UISystem.DragFrom
  if DragFrom then
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      DragFrom.CharacterIndex,
      "_",
      DragFrom.GemSlot,
      "_Cp_Close_Visibility"
    }), UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:InitBuildList()
  local BuildList = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not BuildList then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V3: UniFallView_List is nil")
    return
  end
  self.CurrentBuildItemList = {}
  self.BuildListEntryControllers = {}
  self.BuildListEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(BuildList.BP_OnEntryInitialized, self, self.OnBuildListEntryInitialized)
  self.BuildListEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(BuildList.BP_OnEntryReleased, self, self.OnBuildListEntryReleased)
end

function c_UMG_WP_HilbertActivatorBag_V3:GetBlessingBuildItemList()
  local BlessingItemList = {}
  for _, BlessingID in pairs(self.BlessingModule:GetWPBlessInfo() or {}) do
    local ItemData, bValid = self:GetBuildItemInfo(BlessingID, _SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable)
    if bValid then
      local BlessingInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessingID)
      ItemData.BlessingID = BlessingID
      ItemData.bHasBlessingInfo = nil ~= BlessingInfo
      ItemData.BlessType = BlessingInfo and BlessingInfo.BlessType or nil
      BlessingItemList[#BlessingItemList + 1] = ItemData
    end
  end
  table.sort(BlessingItemList, function(a, b)
    if a.bHasBlessingInfo ~= b.bHasBlessingInfo then
      return a.bHasBlessingInfo
    end
    if a.bHasBlessingInfo and a.BlessType ~= b.BlessType then
      return a.BlessType > b.BlessType
    end
    return a.BlessingID < b.BlessingID
  end)
  return BlessingItemList
end

function c_UMG_WP_HilbertActivatorBag_V3:GetRelicBuildItemList()
  local RelicItemList = {}
  for _, RelicInfo in pairs(self.RelicModule:GetRelicList() or {}) do
    local ItemData = self:GetBuildItemInfo(RelicInfo.RelicID, _SP.DataManager.DBConfig.TableType.C_WantedPosterRelic)
    ItemData.RelicID = RelicInfo.RelicID
    ItemData.Quality = RelicInfo.Quality
    RelicItemList[#RelicItemList + 1] = ItemData
  end
  table.sort(RelicItemList, function(a, b)
    if a.Quality ~= b.Quality then
      return a.Quality > b.Quality
    end
    return a.RelicID < b.RelicID
  end)
  return RelicItemList
end

function c_UMG_WP_HilbertActivatorBag_V3:GetBuildItemInfo(ItemID, ConfigTableType)
  local ItemData = {}
  local ItemConfig = _SP.DataManager:GetTableRowByID(ConfigTableType, ItemID)
  if not ItemConfig then
    return ItemData, false
  end
  ItemData.NameID = ItemConfig.Name
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(ItemConfig.Desc)
  if ItemConfig.DescValue and #ItemConfig.DescValue > 0 then
    DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(ItemConfig.DescValue))
  end
  DescText = _SP.UIUtil.FormatAnnotation_PopupLink(DescText)
  ItemData.DescText = _SP.RichTextUtil.TryRichTextConversation(DescText)
  return ItemData, true
end

function c_UMG_WP_HilbertActivatorBag_V3:RefreshBuildList(InBuildListType)
  local BuildList = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not BuildList then
    return
  end
  self.CurrentBuildListType = InBuildListType
  local bIsBlessing = InBuildListType == TabType.Blessing
  local EmptyTipsTextID = bIsBlessing and 1910000106 or 1910000107
  self.CurrentBuildItemList = bIsBlessing and self:GetBlessingBuildItemList() or self:GetRelicBuildItemList()
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", EmptyTipsTextID)
  local ItemCount = #self.CurrentBuildItemList
  if 0 == ItemCount then
    BuildList:ClearItems()
    self:SetActiveSwitcherIndex(3)
    return
  end
  if BuildList:GetEntryListNum() ~= ItemCount then
    BuildList:BP_SetListItems(ItemCount)
  else
    BuildList:BP_ResetItems(ItemCount)
  end
  self:SetActiveSwitcherIndex(2)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnBuildListEntryInitialized(DelegateID, Index, Widget)
  if nil == Index or not Widget then
    return
  end
  self:ResetBuildListEntry(Widget)
  local ItemData = self.CurrentBuildItemList and self.CurrentBuildItemList[Index + 1] or nil
  if not ItemData then
    return
  end
  if ItemData.NameID then
    Widget.SPTextBlock_BlessingTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.NameID))
    Widget.SPRichTextBlock_ContenBigTips:SetText(ItemData.DescText)
  end
  local bIsBlessing = self.CurrentBuildListType == TabType.Blessing
  local WidgetType = bIsBlessing and "WantedPoster_BlessItem" or "WantedPoster_RelicItem"
  local ItemID = bIsBlessing and ItemData.BlessingID or ItemData.RelicID
  local Controller
  if self.PlatformUIModule then
    Controller = self.PlatformUIModule:GetWidgetController(WidgetType, Widget.WP_Icon, ItemID)
  end
  if Controller then
    self.BuildListEntryControllers[Widget] = Controller
  end
  if Widget.WP_Icon and Widget.WP_Icon.Btn_Click then
    Widget.WP_Icon.Btn_Click:SetIsEnabled(false)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnBuildListEntryReleased(DelegateID, Index, Widget)
  if Widget then
    self:ResetBuildListEntry(Widget)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:ResetBuildListEntry(Widget)
  local Controller = self.BuildListEntryControllers and self.BuildListEntryControllers[Widget] or nil
  if Controller then
    Controller:Release()
    self.BuildListEntryControllers[Widget] = nil
  end
  Widget.Img_Bg_4:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_BondIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Focus:WBPSetFocusState(false)
  Widget.SPTextBlock_BlessingTitle:SetText("")
  Widget.SPRichTextBlock_ContenBigTips:SetText("")
  Widget.Btn_Click:SetIsEnabled(false)
  local IconWidget = Widget.WP_Icon
  if IconWidget then
    if IconWidget.Img_Icon then
      IconWidget.Img_Icon:SetBrushFromTexture(nil)
    end
    if IconWidget.Img_SubIcon then
      IconWidget.Img_SubIcon:SetBrushFromTexture(nil)
    end
    if IconWidget.Img_QualityBg then
      IconWidget.Img_QualityBg:SetBrushFromTexture(nil)
    end
    if IconWidget.Btn_Click then
      IconWidget.Btn_Click:SetIsEnabled(false)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:ClearBuildListEntryControllers()
  for Widget, Controller in pairs(self.BuildListEntryControllers or {}) do
    if Controller then
      Controller:Release()
    end
    self.BuildListEntryControllers[Widget] = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:UnRegisterBuildListEvents()
  if self.BuildListEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuildListEntryInitializedHandle)
    self.BuildListEntryInitializedHandle = nil
  end
  if self.BuildListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuildListEntryReleasedHandle)
    self.BuildListEntryReleasedHandle = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:ReleaseBuildList()
  if self.WidgetBP and self.WidgetBP.UniFallView_List then
    self.WidgetBP.UniFallView_List:ClearItems()
  end
  self:ClearBuildListEntryControllers()
  self:UnRegisterBuildListEvents()
  self.CurrentBuildItemList = {}
  self.CurrentBuildListType = nil
end

function c_UMG_WP_HilbertActivatorBag_V3:ClearTeamAddViceHandle()
  for _, TeamAddViceHandle in pairs(self.TeamAddViceHandleList or {}) do
    TeamAddViceHandle:OnDestroy()
  end
  self.TeamAddViceHandleList = {}
end

function c_UMG_WP_HilbertActivatorBag_V3:CreateTeamAddViceHandle()
  self:ClearTeamAddViceHandle()
  for Index = 1, 3 do
    local ViceWidget = self.WidgetBP["TeamAdd_Vice0" .. Index]
    if ViceWidget then
      self.TeamAddViceHandleList[Index] = _SP.MakeClass(TeamAddViceControllerPath).New(self.ParentSubModule, ViceWidget, self.PlayerDetailDataModule)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:ClearTeamRareDelegates()
  for TeamAddDetailBP, DelegateHandle in pairs(self.BindTeamRareDelegateMap or {}) do
    if DelegateHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(DelegateHandle)
    end
    self.BindTeamRareDelegateMap[TeamAddDetailBP] = nil
  end
  for TeamAddDetailBP, DelegateHandle in pairs(self.BindTagDelegateMap or {}) do
    if DelegateHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(DelegateHandle)
    end
    self.BindTagDelegateMap[TeamAddDetailBP] = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:RefreshTeamPreview()
  if next(self.TeamAddViceHandleList or {}) == nil then
    self:CreateTeamAddViceHandle()
  end
  local CurTeamList = self.PlayerDetailDataModule:GetCurrentTeamList() or {}
  local TeamAddMain = self.WidgetBP.TeamAdd_Main
  local MainCharacterID = CurTeamList[1]
  if MainCharacterID and MainCharacterID > 0 then
    TeamAddMain.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    self:SetWidgetLuaBindingLocalizedText("TeamAdd_Main_Text_Character_Text", 1910000311)
    local CharacterBaseInfo = self.PlayerDetailDataModule:GetCharacterData(MainCharacterID, self.PlayerDetailDataModule.CharacterDataSource.Server)
    local CardLargeIconPath = CharacterBaseInfo and CharacterBaseInfo:GetCardLargeIcon() or nil
    if CardLargeIconPath then
      self.IconLoader:LoadIcon(CardLargeIconPath, self, self.OnLoadMaterialIcon, TeamAddMain.Img_Item, "BaseColorTexture")
    end
    self:SetTeamAddDetail(TeamAddMain.TeamAdd_Details, MainCharacterID)
  else
    TeamAddMain.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    self:SetWidgetLuaBindingLocalizedText("TeamAdd_Main_Text_Empty_Text", 1910000326)
  end
  for Index = 1, 3 do
    local TeamAddViceHandle = self.TeamAddViceHandleList[Index]
    if TeamAddViceHandle then
      TeamAddViceHandle:SetCharacterID(CurTeamList[Index + 1])
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:BindEvent_TeamAdd_Main_Btn_Check_ButtonClickedEvent()
  local CurTeamList = self.PlayerDetailDataModule:GetCurrentTeamList() or {}
  local MainCharacterID = CurTeamList[1]
  if not MainCharacterID or MainCharacterID <= 0 then
    return
  end
  local ActiveParams = {
    DisplayEntry = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal,
    UID = MainCharacterID,
    IsFull = 1,
    RequestDetails = true
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", ActiveParams, "Character")
end

function c_UMG_WP_HilbertActivatorBag_V3:SetTeamAddDetail(TeamAddDetailBP, CharacterID)
  if not TeamAddDetailBP then
    return
  end
  local CharacterBaseInfo = self.PlayerDetailDataModule:GetCharacterData(CharacterID, self.PlayerDetailDataModule.CharacterDataSource.Server)
  if not CharacterBaseInfo then
    return
  end
  local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterBaseInfo.Element_Type)
  if ElementInfo then
    self.IconLoader:LoadIcon(ElementInfo.BigElementIcon, self, self.OnLoadMaterialIcon, TeamAddDetailBP.Icon_Element, "BaseColorTexture")
  end
  local CharacterName = "UnKnown"
  local CharacterNameID = self.PlayerDetailDataModule:GetCharacterNameTransIDFromTable(CharacterBaseInfo.character_id)
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(TeamAddDetailBP.Text_Name, CharacterNameID)
  if bHasTranslated then
    CharacterName = TransContent
  elseif self.PlayerDetailDataModule then
    CharacterName = self.PlayerDetailDataModule:GetCharacterName(CharacterBaseInfo.character_id) or "ErrorCharacterID"
  end
  self:SetWidgetLuaBindingValue("TeamAdd_Main_TeamAdd_Details_Text_Name_Text", CharacterName)
  self:SetWidgetLuaBindingValue("TeamAdd_Main_TeamAdd_Details_Text_LevelNum_Text", CharacterBaseInfo.level)
  TeamAddDetailBP.Text_Level:SetText("Level")
  local OldDelegateHandle = self.BindTeamRareDelegateMap[TeamAddDetailBP]
  if OldDelegateHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(OldDelegateHandle)
  end
  self.BindTeamRareDelegateMap[TeamAddDetailBP] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(TeamAddDetailBP.UniFallView_Star.BP_OnEntryInitialized, self, self.OnEntryTeamRareInitialized)
  local CharacterRare = CharacterBaseInfo.Rare_Type or _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple
  TeamAddDetailBP.UniFallView_Star:BP_SetListItems(CharacterRare)
  if self.BindTagDelegateMap and self.BindTagDelegateMap[TeamAddDetailBP] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTagDelegateMap[TeamAddDetailBP])
    self.BindTagDelegateMap[TeamAddDetailBP] = nil
  end
  TeamAddDetailBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindTagDelegateMap[TeamAddDetailBP] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(TeamAddDetailBP.UniFallView_Tag.BP_OnEntryInitialized, self, self.OnEntryMainTagInitialized)
  local SkillConfig = self:GetCharacterLiquidCostConfig(CharacterBaseInfo.character_id)
  self.MasterTagIndexList = {}
  if SkillConfig then
    self.MasterTagIndexList = SkillConfig.MasterTag or {1, 2}
  end
  TeamAddDetailBP.UniFallView_Tag:BP_SetListItems(#self.MasterTagIndexList)
  if #self.MasterTagIndexList > 0 then
    TeamAddDetailBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:GetCharacterLiquidCostConfig(CharacterCfgID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPCharacterLiquidCost, CharacterCfgID)
end

function c_UMG_WP_HilbertActivatorBag_V3:GetTagConfig(TagID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPGemTag, TagID)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnEntryMainTagInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  if not self.MasterTagIndexList then
    return
  end
  local TagIndex = self.MasterTagIndexList[Index]
  if not TagIndex then
    return
  end
  local TagCfg = self:GetTagConfig(TagIndex)
  if not TagCfg then
    return
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagCfg.GemTypeName))
  self.IconLoader:LoadIcon(TagCfg.TagBgPath, self, self.OnLoadIcon, Widget.Img_Bg)
end

function c_UMG_WP_HilbertActivatorBag_V3:OnEntryTeamRareInitialized(DelegateID, Index, Widget)
  if Widget then
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnLoadIcon(Texture, ImgWidget)
  if ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local DynamicMaterial = ImgWidget:GetDynamicMaterial()
  if DynamicMaterial then
    DynamicMaterial:SetTextureParameterValue(MaterialName, Texture)
  end
end

function c_UMG_WP_HilbertActivatorBag_V3:OnListLoadIcon(Texture, ListWidget, BagIndex, WidgetName, ExpectedGemID)
  if self.UISystem:GetBagGemID(BagIndex) ~= ExpectedGemID then
    return
  end
  local EntryWidget = ListWidget:GetEntryWidgetFromItem(BagIndex - 1)
  if EntryWidget then
    EntryWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

return c_UMG_WP_HilbertActivatorBag_V3
