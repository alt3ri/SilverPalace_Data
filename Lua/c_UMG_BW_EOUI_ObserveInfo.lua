local c_UMG_BW_EOUI_ObserveInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_EOUI_ObserveInfo:StartObserve()
  self:ResetView()
  self:ResetData()
  self.ObserveInfo = self.MainSystem:GetCurrentObserveInfo()
  if not self.ObserveInfo then
    return
  end
  if self.MainSystem:IsObserveMonster() then
    self:PreLoadMonsterObserveInfo()
  else
    self:PreLoadHumanObserveInfo()
  end
  self:CheckCurObserveState()
  self:PlayAnimation("Mist_Admission")
end

function c_UMG_BW_EOUI_ObserveInfo:EndObserve()
  if not self.bIsExposeMonster then
    self.WidgetBP:StopAllAnimations()
    self:PlayAnimation("Common_Exit")
  end
  if self.WidgetBP.Ink_dots_Niagara then
    self.WidgetBP.Ink_dots_Niagara:DeactivateSystem()
  end
  if self.WidgetBP.Mist_Admission and self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Mist_Admission) then
    self:StopAnimation("Mist_Admission")
  end
  self:SetWidgetLuaBindingValue("Vis_RedVFX", UE.ESlateVisibility.Collapsed)
  self:PlayAnimation("Mist_exit")
  self.bPlayingMist_exit = true
end

function c_UMG_BW_EOUI_ObserveInfo:Close()
  self:ResetView()
  self:ResetData()
end

function c_UMG_BW_EOUI_ObserveInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MonsterInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MonsterInfoText_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MonsterInfoText_Organization = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_MonsterInfoCharacter = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_MonsterInfoMonster = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_MonsterInfoReward = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherIndex_Platform = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SwitcherIndex_ObserveState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_Identify = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExposeProgress = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_ExitObserveButton_Normal = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherIndex_Progress = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HumanInfoText_Area = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HumanInfoText_Desc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_ExitObserveButton_Danger = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_ExposeButton = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExposeButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StaticText_MonsterDanger = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HumanInfoText_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_RedVFX = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SwitcherIndex_DropState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_NoDrop = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Danger_Level_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_DangerLevel_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.WidgetBinding.SW_Danger_Level_ActiveWidgetIndex = 0
  self.WidgetBinding.MonsterInfoVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.MonsterInfoText_Organization = ""
  self.WidgetBinding.SwitcherIndex_ObserveState = 0
  self.WidgetBinding.ExposeProgress = "0<S_White_28_A>%</>"
  self.WidgetBinding.SwitcherIndex_Progress = 0
  self.WidgetBinding.ExposeButtonVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_RedVFX = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.SwitcherIndex_DropState = 0
  self.WidgetBinding.WidgetSwitcher_DangerLevel_ActiveWidgetIndex = 0
  self.WidgetBinding.SwitcherIndex_Platform = 0
  self:InitializeIconLoader()
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.WidgetBP.UniFallView_Monster then
    self.WidgetBP.UniFallView_Monster:SetScrollBarVisibility(UE.ESlateVisibility.Collapsed)
    self.OnEntryInitializedHandle_Monster = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Monster.BP_OnEntryInitialized, self, self.OnMonsterEntryInitialized)
  end
  if self.WidgetBP.UniFallView_Personality then
    self.WidgetBP.UniFallView_Personality:SetScrollBarVisibility(UE.ESlateVisibility.Collapsed)
    self.OnEntryInitializedHandle_Personality = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Personality.BP_OnEntryInitialized, self, self.OnPersonalityEntryInitialized)
  end
  self.MonsterObserveInfo = {}
  self.bCoreTick = false
  self.bInProgress = false
  self.TimeToShowMaxProgress = self.TimeToShowMaxProgress or 0.25
  self.Timer_ShowMaxProgress = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ShowMaxProgress:Bind(self, self.OnShowMaxProgressEnd)
  self.bIsExposeMonster = false
  self.bAlreadyMaxProgress = false
  self.MonsterEntryControllerList = {}
  self.WidgetBinding.SwitcherIndex_Platform = 0
end

function c_UMG_BW_EOUI_ObserveInfo:UpdateStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_MonsterInfoCharacter", 1020000005)
  self:SetWidgetLuaBindingLocalizedText("StaticText_MonsterInfoMonster", 1020000006)
  self:SetWidgetLuaBindingLocalizedText("StaticText_MonsterInfoReward", 1020000007)
  self:SetWidgetLuaBindingLocalizedText("StaticText_Identify", 1020000001)
  self:SetWidgetLuaBindingLocalizedText("StaticText_ExitObserveButton_Normal", 1020000002)
  self:SetWidgetLuaBindingLocalizedText("StaticText_ExitObserveButton_Danger", 1020000003)
  self:SetWidgetLuaBindingLocalizedText("StaticText_ExposeButton", 1020000004)
  self:SetWidgetLuaBindingLocalizedText("StaticText_MonsterDanger", 1020000008)
  self:SetWidgetLuaBindingLocalizedText("StaticText_NoDrop", 1020000010)
end

function c_UMG_BW_EOUI_ObserveInfo:OnUnInitialize()
  if self.DropItemLoadHandle then
    _SP.UIManager.UIItemBPManager:ReleaseCommonItemLoad(self.DropItemLoadHandle)
    self.DropItemLoadHandle = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle_Monster)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle_Personality)
  self:ResetData()
  self:UnInitializeIconLoader()
end

function c_UMG_BW_EOUI_ObserveInfo:OnShow()
  self:UpdateStaticText()
end

function c_UMG_BW_EOUI_ObserveInfo:OnHidden()
  if self.DropItemLoadHandle then
    _SP.UIManager.UIItemBPManager:ReleaseCommonItemLoad(self.DropItemLoadHandle)
    self.DropItemLoadHandle = nil
  end
end

function c_UMG_BW_EOUI_ObserveInfo:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  local Progress = self.ObserveInfo.CurrentProgress
  if Progress < self.MainSystem:GetMaxObserveProgress() and self.bInProgress then
    self:UpdateProgressBar(Progress)
  end
  self.Timer_ShowMaxProgress:TickEvent(DeltaTime)
end

function c_UMG_BW_EOUI_ObserveInfo:PreLoadMonsterObserveInfo()
  self.MonsterObserveInfo = self.MainSystem:GetMonsterObserveInfo(self.ObserveInfo.EnterBattleID)
  if not self.MonsterObserveInfo then
    return
  end
  for _, MonsterInfo in ipairs(self.MonsterObserveInfo.MonsterList) do
    local MonsterEntryController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/ModuleSystem/lt_BW_EOUI_MonsterEntryController").New(MonsterInfo, self)
    self.MonsterEntryControllerList[#self.MonsterEntryControllerList + 1] = MonsterEntryController
  end
  self.WidgetBP.UniFallView_Monster:BP_SetListItems(#self.MonsterObserveInfo.MonsterList)
  self.WidgetBP.UniFallView_Personality:BP_SetListItems(#self.MonsterObserveInfo.PersonalityList)
  if self.MainSystem.ExposeLimitSystem then
    local bCanShowDropItem = self.MainSystem.ExposeLimitSystem:IsExposeLimitDrop()
    if bCanShowDropItem then
      self:SetWidgetLuaBindingValue("SwitcherIndex_DropState", 0)
      local ItemDataList = self.MonsterObserveInfo.DropItemList
      self.DropItemLoadHandle = _SP.UIManager.UIItemBPManager:OnAsyncGetCommonItemBPList(self.ControllerID, ItemDataList, _SP.UIManager.UIManagerConfig.BPType.DropItem, self, self.OnDropItemListLoaded)
    else
      self:SetWidgetLuaBindingValue("SwitcherIndex_DropState", 1)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("MonsterInfoText_Name", self.MonsterObserveInfo.NameDescID)
  self:SetWidgetLuaBindingLocalizedText("MonsterInfoText_Organization", self.MonsterObserveInfo.OrganizationDescID)
end

function c_UMG_BW_EOUI_ObserveInfo:PreLoadHumanObserveInfo()
  local HumanObserveInfo = self.MainSystem:GetHumanObserveInfo(self.ObserveInfo.NPCTitleID, self.ObserveInfo.NPCDescID)
  self:SetWidgetLuaBindingLocalizedText("HumanInfoText_Name", HumanObserveInfo.TitleTextID)
  self:SetWidgetLuaBindingLocalizedText("HumanInfoText_Desc", HumanObserveInfo.DescTextID)
  local SubRegionNameID = self.MainSystem:GetSubRegionName(self.ObserveInfo.NPCSubRegionID)
  if -1 == SubRegionNameID then
    self:SetWidgetLuaBindingValue("HumanInfoText_Area", "")
  else
    self:SetWidgetLuaBindingLocalizedText("HumanInfoText_Area", SubRegionNameID)
  end
end

function c_UMG_BW_EOUI_ObserveInfo:OnMonsterEntryInitialized(DelegateID, ItemIndex, Widget)
  local MonsterEntryController = self.MonsterEntryControllerList[ItemIndex + 1]
  if MonsterEntryController then
    MonsterEntryController:SetWidgetBP(Widget)
  end
end

function c_UMG_BW_EOUI_ObserveInfo:OnPersonalityEntryInitialized(DelegateID, ItemIndex, Widget)
  local CurPersonality = self.MonsterObserveInfo.PersonalityList[ItemIndex + 1]
  if not CurPersonality then
    return
  end
  if CurPersonality.BackgroundType and type(CurPersonality.BackgroundType) == "number" then
    Widget.WidgetSwitcher_Background:SetActiveWidgetIndex(CurPersonality.BackgroundType - 1)
  end
  Widget.TextBlock_Desc:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurPersonality.NameID))
end

function c_UMG_BW_EOUI_ObserveInfo:OnDropItemListLoaded(WidgetList, Args)
  if self.WidgetBP and self.WidgetBP.HorizontalBox_DropItem and self.WidgetBP.HorizontalBox_DropItem:IsValid() then
    self.WidgetBP.HorizontalBox_DropItem:ClearChildren()
    self.DropItemWidgetList = WidgetList
    for _, Widget in pairs(WidgetList) do
      local CurHorizontalBoxSlot = self.WidgetBP.HorizontalBox_DropItem:AddChildToHorizontalBox(Widget)
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local Margin = UE.FMargin()
      local PaddingRight = self.WidgetBP.DropItemInterval or 10
      Margin.Right = PaddingRight
      CurHorizontalBoxSlot:SetPadding(Margin)
    end
  end
end

function c_UMG_BW_EOUI_ObserveInfo:CheckCurObserveState()
  self.bAlreadyMaxProgress = self.ObserveInfo.CurrentProgress >= self.MainSystem:GetMaxObserveProgress()
  if self.ObserveInfo.CurrentProgress >= self.MainSystem:GetMaxObserveProgress() then
    self.bInProgress = false
    self:ShowObserveInfo()
  else
    self:SetWidgetLuaBindingValue("SwitcherIndex_ObserveState", 0)
    self.bInProgress = true
    self:SetWidgetLuaBindingValue("SwitcherIndex_ObserveState", 0)
    self:PlayAnimation("Common_Admission")
  end
end

function c_UMG_BW_EOUI_ObserveInfo:ShowObserveInfo()
  if self.MainSystem:IsObserveMonster() then
    local RoleManagerModule = self:GetOtherSubModule("RoleManager")
    if RoleManagerModule and RoleManagerModule:IsRidingState() then
      self:SetWidgetLuaBindingValue("ExposeButtonVis", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("ExposeButtonVis", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self:SetWidgetLuaBindingValue("MonsterInfoVis", UE.ESlateVisibility.SelfHitTestInvisible)
    if 1 == self.MonsterObserveInfo.DangerDegree then
      self:SetWidgetLuaBindingValue("SwitcherIndex_ObserveState", 2)
      self:PlayAnimation("SettleAccounts_1")
      self.WidgetBinding.WidgetSwitcher_DangerLevel_ActiveWidgetIndex = 0
      self.WidgetBinding.SW_Danger_Level_ActiveWidgetIndex = 0
    elseif 2 == self.MonsterObserveInfo.DangerDegree then
      self:SetWidgetLuaBindingValue("SwitcherIndex_ObserveState", 2)
      self:PlayAnimation("SettleAccounts_2")
      self.WidgetBinding.WidgetSwitcher_DangerLevel_ActiveWidgetIndex = 1
      self.WidgetBinding.SW_Danger_Level_ActiveWidgetIndex = 1
    elseif 3 == self.MonsterObserveInfo.DangerDegree then
      self:SetWidgetLuaBindingValue("SwitcherIndex_ObserveState", 2)
      self:PlayAnimation("SettleAccounts_3")
      self.WidgetBinding.WidgetSwitcher_DangerLevel_ActiveWidgetIndex = 2
      self.WidgetBinding.SW_Danger_Level_ActiveWidgetIndex = 2
    end
    self:SetWidgetLuaBindingValue("Vis_RedVFX", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("SwitcherIndex_ObserveState", 1)
    if self.bAlreadyMaxProgress then
      self:PlayAnimation("FadeIn")
    else
      self:PlayAnimation("Settlement_Anim")
    end
  end
end

function c_UMG_BW_EOUI_ObserveInfo:OnShowMaxProgressEnd()
  self.bCoreTick = false
  self:ShowObserveInfo()
end

function c_UMG_BW_EOUI_ObserveInfo:OnProgressReachMax()
  if self.bInProgress then
    self.bInProgress = false
    self:ShowObserveInfo()
  end
end

function c_UMG_BW_EOUI_ObserveInfo:OnExposeMonster()
  self.bIsExposeMonster = true
  if self.MonsterObserveInfo and self.MonsterObserveInfo.Tier then
    self:StopAnimation("SettleAccounts_1")
    self:StopAnimation("SettleAccounts_2")
    self:StopAnimation("SettleAccounts_3")
    self.WidgetBP:StopAnimation(self.WidgetBP.Expose_Loop)
    self:PlayAnimation("Expose_Enemy_Anim")
  end
end

function c_UMG_BW_EOUI_ObserveInfo:ResetView()
  self.WidgetBP:StopAllAnimations()
  self:StopAnimation("Mist_exit")
  self.bPlayingMist_exit = false
  self:PlayAnimation("Reset")
  self.Timer_ShowMaxProgress:Reset()
  self.WidgetBP.HorizontalBox_DropItem:ClearChildren()
  self.WidgetBP.UniFallView_Monster:BP_SetListItems(0)
  self.WidgetBP.UniFallView_Personality:BP_SetListItems(0)
  self:SetWidgetLuaBindingValue("ExposeButtonVis", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_EOUI_ObserveInfo:ResetData()
  if self.DropItemWidgetList and #self.DropItemWidgetList > 0 then
    _SP.UIManager.UIItemBPManager:RecycleItemBP(_SP.UIManager.UIManagerConfig.BPType.DropItem.BPPath, self.DropItemWidgetList)
    self.DropItemWidgetList = {}
  end
  for _, MonsterEntryController in ipairs(self.MonsterEntryControllerList) do
    MonsterEntryController:OnDestruct()
  end
  self.MonsterEntryControllerList = {}
  self.bIsExposeMonster = false
  self.bCoreTick = false
  self.bInProgress = false
  self:SetWidgetLuaBindingValue("MonsterInfoVis", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_EOUI_ObserveInfo:Mist_Admission_OnAnimationEnd()
end

function c_UMG_BW_EOUI_ObserveInfo:Mist_exit_OnAnimationEnd()
  if self.bPlayingMist_exit then
    self.MainSystem:CloseObserveUI()
  end
end

function c_UMG_BW_EOUI_ObserveInfo:UpdateProgressBar(Progress)
  if type(Progress) == "number" then
    Progress = math.floor(Progress)
    if 99 == Progress then
      Progress = 100
    end
    local ProgressText = tostring(Progress) .. "<S_White_28_A>%</>"
    self:SetWidgetLuaBindingValue("ExposeProgress", ProgressText)
  end
end

function c_UMG_BW_EOUI_ObserveInfo:Button_Expose_Moblie_OnButtonClicked()
  self.MainSystem:TryExposeMonster()
end

function c_UMG_BW_EOUI_ObserveInfo:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BW_EOUI_ObserveInfo:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BW_EOUI_ObserveInfo:LoadIcon(IconPath, LuaObject, Callback, ...)
  if self.IconLoader then
    self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
  end
end

function c_UMG_BW_EOUI_ObserveInfo:LoadIconList(IconPathList, LuaObject, Callback, ...)
  if self.IconLoader then
    self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
  end
end

return c_UMG_BW_EOUI_ObserveInfo
