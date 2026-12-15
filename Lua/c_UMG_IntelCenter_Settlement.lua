local c_UMG_IntelCenter_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local PHASE_INGAME = "InGame"
local PHASE_PREVIEW = "Preview"
local PHASE_DETAIL = "Detail"
local COMPLETE_WIDGET_NAME = "UMG_IntelCenter_CompleteSettlement_V2"
local INTERRUPT_WIDGET_NAME = "UMG_IntelCenter_InterruptSettlement_V2"

function c_UMG_IntelCenter_Settlement:_InitializeSettlementMode()
  if self.WidgetName == COMPLETE_WIDGET_NAME then
    self._IsCompleteState = true
    self._HasValidSettlementMode = true
  elseif self.WidgetName == INTERRUPT_WIDGET_NAME then
    self._IsCompleteState = false
    self._HasValidSettlementMode = true
  else
    self._IsCompleteState = nil
    self._HasValidSettlementMode = false
    _SP.Logger.LogError(string.format("[Settlement] Unsupported WidgetName:%s", tostring(self.WidgetName)))
  end
end

function c_UMG_IntelCenter_Settlement:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_IntelCenter_Settlement:_IsCurrentSettlementState()
  local sys = self:_GetSettlementSystem()
  if not (self._HasValidSettlementMode and sys) or sys._Data == nil or not sys.IsComplete then
    return false
  end
  return sys:IsComplete() == self._IsCompleteState
end

function c_UMG_IntelCenter_Settlement:OnInitialize()
  self:_InitializeSettlementMode()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VB_Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Currency_Light_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPNamedSlot_InGameInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CliamReward_Refresh_ClaimPrompt_Refresh_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardSettlement_ClaimPrompt_Settlement_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogFormat("[Settlement] OnInitialize WidgetName=%s", tostring(self.WidgetName))
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._AttachedSlotChildren = {}
  self._CurrentPhase = PHASE_INGAME
  self:_RegisterBtnClickAreas()
  self._FilteredBreakdown = {}
  self._RewardEntryClickHandles = {}
  self._CurrentRewardItems = {}
  self._RewardPreviewClickHandles = {}
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.PopupModule = Popup
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if not self.PopupModule then
    _SP.Logger.LogWarn("[Settlement] Popup module not found, stamina currency widget disabled")
  end
  if not self.IntelCenterModule then
    _SP.Logger.LogWarn("[Settlement] IntelCenter module not found, stamina currency widget disabled")
  end
  local rs = self.WidgetBP and self.WidgetBP.RewardSettlement
  local rewardList = rs and rs.List_ObtainItems
  if rewardList and rewardList.BP_OnEntryInitialized then
    self._RewardEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(rewardList.BP_OnEntryInitialized, self, self._OnRewardEntryInitialized)
  end
  if rewardList and rewardList.BP_OnEntryReleased then
    self._RewardEntryReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(rewardList.BP_OnEntryReleased, self, self._OnRewardEntryReleased)
  end
  local cr = self.WidgetBP and self.WidgetBP.CliamReward_Refresh
  local previewList = cr and cr.UniFallView_RewardPreview
  if previewList and previewList.BP_OnEntryInitialized then
    self._RewardPreviewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(previewList.BP_OnEntryInitialized, self, self._OnRewardPreviewEntryInitialized)
  end
  if previewList and previewList.BP_OnEntryReleased then
    self._RewardPreviewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(previewList.BP_OnEntryReleased, self, self._OnRewardPreviewEntryReleased)
  end
  local sysSettlement = self:_GetSettlementSystem()
  if sysSettlement and sysSettlement.RegisterDataChangedDelegate then
    self._DataChangedBindID = sysSettlement:RegisterDataChangedDelegate(self, self._OnDataChanged)
  end
  self.WidgetBP.Btn_Dark_1.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Right\"/>")
  self.WidgetBP.Btn_Dark_2.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Left\"/>")
  self.WidgetBP.Btn_Currency_Light.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Top\"/>")
  self:SetWidgetLuaBindingLocalizedText("CliamReward_Refresh_ClaimPrompt_Refresh_SPTxt_TitleItem_Text", 1890210286)
  self:SetWidgetLuaBindingLocalizedText("RewardSettlement_ClaimPrompt_Settlement_SPTxt_TitleItem_Text", 1890210286)
end

function c_UMG_IntelCenter_Settlement:OnUnInitialize()
  _SP.Logger.LogFormat("[Settlement] OnUnInitialize WidgetName=%s", tostring(self.WidgetName))
  if self._DataChangedBindID then
    local sysSettlement = self:_GetSettlementSystem()
    if sysSettlement and sysSettlement.UnRegisterDataChangedDelegate then
      sysSettlement:UnRegisterDataChangedDelegate(self._DataChangedBindID)
    end
    self._DataChangedBindID = nil
  end
  self:_UnregisterBtnClickAreas()
  if self._RewardEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardEntryInitHandle)
    self._RewardEntryInitHandle = nil
  end
  if self._RewardEntryReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardEntryReleaseHandle)
    self._RewardEntryReleaseHandle = nil
  end
  if self._RewardEntryClickHandles then
    for _, h in pairs(self._RewardEntryClickHandles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
    end
    self._RewardEntryClickHandles = nil
  end
  if self._RewardPreviewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardPreviewInitHandle)
    self._RewardPreviewInitHandle = nil
  end
  if self._RewardPreviewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardPreviewReleaseHandle)
    self._RewardPreviewReleaseHandle = nil
  end
  if self._RewardPreviewClickHandles then
    for _, h in pairs(self._RewardPreviewClickHandles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
    end
    self._RewardPreviewClickHandles = nil
  end
  self._CurrentRewardItems = nil
  self.PopupSystem = nil
  self._FilteredBreakdown = nil
  self.IntelCenterModule = nil
  self.PopupModule = nil
  if self._AttachedSlotChildren then
    for _, childWidgetName in pairs(self._AttachedSlotChildren) do
      self.ParentSubModule:CloseWidget(childWidgetName)
    end
    self._AttachedSlotChildren = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_IntelCenter_Settlement:_RegisterBtnClickAreas()
  self._BtnHandles = {}
  
  local function reg(key, btn, callback)
    if btn and btn.Btn_ClickArea and btn.Btn_ClickArea.OnClicked then
      self._BtnHandles[key] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(btn.Btn_ClickArea.OnClicked, self, callback)
    end
  end
  
  local wbp = self.WidgetBP
  reg("Btn_Dark_1", wbp and wbp.Btn_Dark_1, self._OnBtnDark1Clicked)
  reg("Btn_Dark_2", wbp and wbp.Btn_Dark_2, self._OnBtnDark2Clicked)
  reg("Btn_Currency_Light", wbp and wbp.Btn_Currency_Light, self._OnBtnCurrencyLightClicked)
  local cr = wbp and wbp.CliamReward_Refresh
  reg("CR_Btn_Add", cr and cr.Btn_Add, self._OnCRBtnAddClicked)
  reg("CR_Btn_Reduce", cr and cr.Btn_Reduce, self._OnCRBtnReduceClicked)
end

function c_UMG_IntelCenter_Settlement:_UnregisterBtnClickAreas()
  if not self._BtnHandles then
    return
  end
  for _, h in pairs(self._BtnHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
  end
  self._BtnHandles = nil
end

function c_UMG_IntelCenter_Settlement:_OnBtnDark1Clicked()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local phase = self._CurrentPhase
  if phase == PHASE_PREVIEW then
    if self._IsCompleteState then
      local isFirstWin = sys.IsFirstWin and sys:IsFirstWin() or false
      if isFirstWin then
        if sys._BoxReward_DoSkip then
          sys:_BoxReward_DoSkip()
        end
      elseif sys._BoxReward_DoSkipAndExit then
        sys:_BoxReward_DoSkipAndExit()
      end
    elseif sys._BoxReward_DoSkipAndExit then
      sys:_BoxReward_DoSkipAndExit()
    end
  elseif phase == PHASE_DETAIL and sys._BoxReward_DoExit then
    sys:_BoxReward_DoExit()
  end
end

function c_UMG_IntelCenter_Settlement:_OnBtnDark2Clicked()
  local phase = self._CurrentPhase
  if phase ~= PHASE_PREVIEW and phase ~= PHASE_DETAIL then
    return
  end
  local sys = self:_GetSettlementSystem()
  if sys and sys._BoxReward_DoRestart then
    sys:_BoxReward_DoRestart()
  end
end

function c_UMG_IntelCenter_Settlement:_OnBtnCurrencyLightClicked()
  if self._CurrentPhase ~= PHASE_PREVIEW then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  if sys.BoxReward_OnRightBtnClicked then
    sys:BoxReward_OnRightBtnClicked()
  end
end

function c_UMG_IntelCenter_Settlement:_GotoDetailPhase()
  self._CurrentPhase = PHASE_DETAIL
  self:_RefreshUI()
  self:_RefreshPhaseFocus()
end

function c_UMG_IntelCenter_Settlement:_OnCRBtnAddClicked()
  if self._CurrentPhase ~= PHASE_PREVIEW then
    return
  end
  local sys = self:_GetSettlementSystem()
  if sys and sys.BoxReward_OnNextClicked then
    sys:BoxReward_OnNextClicked()
  end
end

function c_UMG_IntelCenter_Settlement:_OnCRBtnReduceClicked()
  if self._CurrentPhase ~= PHASE_PREVIEW then
    return
  end
  local sys = self:_GetSettlementSystem()
  if sys and sys.BoxReward_OnPrevClicked then
    sys:BoxReward_OnPrevClicked()
  end
end

function c_UMG_IntelCenter_Settlement:OnShow()
  if not self._HasValidSettlementMode then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    _SP.Logger.LogError("[Settlement:OnShow] SysSettlementUI not found")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1860000019)
  self:_DynamicAttachSlots()
  if sys:GetSkipFirstPage() then
    self._CurrentPhase = PHASE_PREVIEW
  else
    self._CurrentPhase = PHASE_INGAME
  end
  self:_RefreshUI()
  self:_RefreshPhaseFocus()
  self:_InitCurrencyWidget()
end

function c_UMG_IntelCenter_Settlement:OnHidden()
end

function c_UMG_IntelCenter_Settlement:_OnDataChanged(Params)
  if Params and Params.bGotoDetailPhase then
    self:_GotoDetailPhase()
  else
    self:_RefreshUI()
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshUI()
  if not self._HasValidSettlementMode then
    return
  end
  self:_LoadTitleIcon()
  self:_RefreshTitleText()
  self:_RefreshClosePromptText()
  self:_RefreshPhaseVisibility()
  self:_RefreshButtonsByPhase()
  self:_RefreshCliamRewardRefresh()
  self:_RefreshRewardSettlement()
end

function c_UMG_IntelCenter_Settlement:_RefreshRewardSettlement()
  local rs = self.WidgetBP and self.WidgetBP.RewardSettlement
  local listWidget = rs and rs.List_ObtainItems
  if not listWidget then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  if listWidget.SetVisibility then
    listWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self._FilteredBreakdown = sys:Reward_GetItems()
  local count = #self._FilteredBreakdown
  if count > 0 then
    if listWidget.BP_SetListItems then
      listWidget:BP_SetListItems(count)
    end
  elseif listWidget.ClearItems then
    listWidget:ClearItems()
  end
end

function c_UMG_IntelCenter_Settlement:_OnRewardEntryInitialized(_DelegateID, Index, itemWidget)
  local luaIndex = Index + 1
  local data = self._FilteredBreakdown and self._FilteredBreakdown[luaIndex]
  if not data or not itemWidget then
    return
  end
  local TagTable
  if data.bIsFirstClear then
    TagTable = {corner_tag_index = 1, corner_tag_type = 2}
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, data.itemId, tostring(data.itemNum or 0), nil, true, TagTable)
  if itemWidget.Btn_ClickArea and itemWidget.Btn_ClickArea.OnClicked then
    if self._RewardEntryClickHandles[luaIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardEntryClickHandles[luaIndex])
    end
    self._RewardEntryClickHandles[luaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self._OnRewardItemClicked, luaIndex)
  end
end

function c_UMG_IntelCenter_Settlement:_OnRewardEntryReleased(_DelegateID, Index, _itemWidget)
  local luaIndex = Index + 1
  local h = self._RewardEntryClickHandles and self._RewardEntryClickHandles[luaIndex]
  if h then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
    self._RewardEntryClickHandles[luaIndex] = nil
  end
end

function c_UMG_IntelCenter_Settlement:_OnRewardItemClicked(_DelegateID, luaIndex)
  if not self.PopupSystem then
    return
  end
  local items = self._FilteredBreakdown or {}
  local ids = {}
  for i, v in ipairs(items) do
    ids[i] = v.itemId
  end
  local args = {ItemListIds = ids, CurClickIndex = luaIndex}
  local sys = self:_GetSettlementSystem()
  if sys and (sys:IsBalatro() or sys:IsBalatroEntranceUI()) then
    args.isShowJumpLocked = true
  end
  if sys and sys.IsGinkgoCafe and sys:IsGinkgoCafe() then
    self.PopupSystem:OnOpenPropsTips(args)
  else
    self.PopupSystem:OnShowPropsTips(args)
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshCliamRewardRefresh()
  local cr = self.WidgetBP and self.WidgetBP.CliamReward_Refresh
  if not cr then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  if cr.SW_State and cr.SW_State.SetActiveWidgetIndex then
    cr.SW_State:SetActiveWidgetIndex(self._IsCompleteState and 0 or 1)
  end
  local current = sys.BoxReward_GetCurrentBoxNum and sys:BoxReward_GetCurrentBoxNum() or 0
  local max = sys.BoxReward_GetMaxBoxNum and sys:BoxReward_GetMaxBoxNum() or 0
  local hasReward = max > 0
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local locTab = self.ParentSubModule.SubModuleConfig.LocIDTable
  local mlm = _SP.MultiLanguageManager
  local countText
  if not hasReward then
    countText = "0"
  else
    local fmtLocID = locIDs.CliamReward_Refresh_BoxNum_Format
    if fmtLocID and fmtLocID > 0 then
      local fmt = mlm:GetLanguageTransData(fmtLocID)
      countText = _SP.LocalizeUtil.FormatText(fmt, tostring(current), tostring(max))
    else
      countText = string.format("%d/%d", current, max)
    end
  end
  if cr.Text_Count_Complete and cr.Text_Count_Complete.SetText then
    cr.Text_Count_Complete:SetText(countText)
  end
  if cr.Text_Count_Interrupt and cr.Text_Count_Interrupt.SetText then
    cr.Text_Count_Interrupt:SetText(countText)
  end
  local showBoxControls = sys.BoxReward_ShouldShowBoxControls and sys:BoxReward_ShouldShowBoxControls() or false
  local visibleVis = UE.ESlateVisibility.SelfHitTestInvisible
  local hiddenVis = UE.ESlateVisibility.Collapsed
  if cr.Overlay_Add and cr.Overlay_Add.SetVisibility then
    cr.Overlay_Add:SetVisibility(showBoxControls and visibleVis or hiddenVis)
  end
  if cr.Overlay_Reduce and cr.Overlay_Reduce.SetVisibility then
    cr.Overlay_Reduce:SetVisibility(showBoxControls and visibleVis or hiddenVis)
  end
  if showBoxControls then
    if cr.Btn_Add and cr.Btn_Add.SetIsEnabled then
      cr.Btn_Add:SetIsEnabled(sys:BoxReward_CanNext())
    end
    if cr.Btn_Reduce and cr.Btn_Reduce.SetIsEnabled then
      cr.Btn_Reduce:SetIsEnabled(sys:BoxReward_CanPrev())
    end
  end
  if cr.Text_Description and cr.Text_Description.SetText then
    local hintLocID
    if sys and sys:IsGinkgoCafe() then
      hintLocID = hasReward and locTab.Hint_Complete_Coffee or locTab.Hint_Incomplete_Coffee
    else
      hintLocID = hasReward and locTab.Hint_Complete or locTab.Hint_Incomplete
    end
    if hintLocID and hintLocID > 0 then
      cr.Text_Description:SetText(mlm:GetLanguageTransData(hintLocID))
    else
      cr.Text_Description:SetText("")
    end
  end
  self:_RefreshRewardPreviewList()
end

function c_UMG_IntelCenter_Settlement:_RefreshRewardPreviewList()
  local cr = self.WidgetBP and self.WidgetBP.CliamReward_Refresh
  local previewList = cr and cr.UniFallView_RewardPreview
  if not previewList then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  self._CurrentRewardItems = sys:BoxReward_GetRewardItems() or {}
  local max = sys.BoxReward_GetMaxBoxNum and sys:BoxReward_GetMaxBoxNum() or 0
  local allZero = true
  for _, item in ipairs(self._CurrentRewardItems) do
    if (item.itemNum or 0) > 0 then
      allZero = false
      break
    end
  end
  local isEmpty = 0 == max and allZero
  if previewList.SetVisibility then
    previewList:SetVisibility(isEmpty and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if previewList.BP_SetListItems then
    local count = isEmpty and 0 or #self._CurrentRewardItems
    if previewList:GetEntryListNum() ~= count then
      previewList:BP_SetListItems(count)
    else
      for index = 0, count - 1 do
        previewList:UpdateEntryByIndex(index)
      end
    end
  end
end

function c_UMG_IntelCenter_Settlement:_OnRewardPreviewEntryInitialized(_DelegateID, Index, itemWidget)
  local luaIndex = Index + 1
  local data = self._CurrentRewardItems and self._CurrentRewardItems[luaIndex]
  if not data or not itemWidget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, data.itemId, tostring(data.itemNum or 0), nil, true)
  if itemWidget.Btn_ClickArea and itemWidget.Btn_ClickArea.OnClicked then
    if self._RewardPreviewClickHandles[luaIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardPreviewClickHandles[luaIndex])
    end
    self._RewardPreviewClickHandles[luaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self._OnRewardPreviewItemClicked, luaIndex)
  end
end

function c_UMG_IntelCenter_Settlement:_OnRewardPreviewEntryReleased(_DelegateID, Index, _itemWidget)
  local luaIndex = Index + 1
  local h = self._RewardPreviewClickHandles and self._RewardPreviewClickHandles[luaIndex]
  if h then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
    self._RewardPreviewClickHandles[luaIndex] = nil
  end
end

function c_UMG_IntelCenter_Settlement:_OnRewardPreviewItemClicked(_DelegateID, luaIndex)
  if not self.PopupSystem then
    return
  end
  local items = self._CurrentRewardItems or {}
  local ids = {}
  for i, v in ipairs(items) do
    ids[i] = v.itemId
  end
  local args = {ItemListIds = ids, CurClickIndex = luaIndex}
  local sys = self:_GetSettlementSystem()
  if sys and (sys:IsBalatro() or sys:IsBalatroEntranceUI()) then
    args.isShowJumpLocked = true
  end
  if sys and sys.IsGinkgoCafe and sys:IsGinkgoCafe() then
    self.PopupSystem:OnOpenPropsTips(args)
  else
    self.PopupSystem:OnShowPropsTips(args)
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshTitleText()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local sys = self:_GetSettlementSystem()
  local bCoffee = sys and sys.IsGinkgoCafe and sys:IsGinkgoCafe()
  local locID
  if self._IsCompleteState then
    locID = bCoffee and locIDs.Settlement_TitleDone_Coffee or locIDs.Settlement_TitleDone
  else
    locID = bCoffee and locIDs.Settlement_TitleInterrupt_Coffee or locIDs.Settlement_TitleInterrupt
  end
  if locID and locID > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", locID)
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshClosePromptText()
  if not self.WidgetBP or not self.WidgetBP.ClosePrompt then
    return
  end
  local locID = self.ParentSubModule.SubModuleConfig.LocIDs.Settlement_ClosePrompt
  if not locID or locID <= 0 then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_Text_Close_Text", locID)
  local prompt = self.WidgetBP.ClosePrompt
  if prompt.UMG_InputPrompt and prompt.UMG_InputPrompt.Text_Text and prompt.UMG_InputPrompt.Text_Text.SetText then
    local txt = _SP.MultiLanguageManager:GetLanguageTransData(locID)
    prompt.UMG_InputPrompt.Text_Text:SetText(txt)
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshPhaseVisibility()
  local phase = self._CurrentPhase
  local visibleVis = UE.ESlateVisibility.SelfHitTestInvisible
  local hiddenVis = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("SPNamedSlot_InGameInfo_Visibility", phase == PHASE_INGAME and visibleVis or hiddenVis)
  local cr = self.WidgetBP and self.WidgetBP.CliamReward_Refresh
  local rs = self.WidgetBP and self.WidgetBP.RewardSettlement
  if cr and cr.SetVisibility then
    cr:SetVisibility(phase == PHASE_PREVIEW and visibleVis or hiddenVis)
  end
  if rs and rs.SetVisibility then
    rs:SetVisibility(phase == PHASE_DETAIL and visibleVis or hiddenVis)
  end
  if cr and cr.Root and cr.Root.SetVisibility then
    cr.Root:SetVisibility(phase == PHASE_PREVIEW and visibleVis or hiddenVis)
  end
  if rs and rs.Root and rs.Root.SetVisibility then
    rs.Root:SetVisibility(phase == PHASE_DETAIL and visibleVis or hiddenVis)
  end
  if self.WidgetBP and self.WidgetBP.ClosePrompt and self.WidgetBP.ClosePrompt.SetVisibility then
    self.WidgetBP.ClosePrompt:SetVisibility(phase == PHASE_INGAME and visibleVis or hiddenVis)
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshPhaseFocus()
  if not self:_IsCurrentSettlementState() then
    return
  end
  local phase = self._CurrentPhase
  local wbp = self.WidgetBP
  local targetWidget
  if phase == PHASE_INGAME then
    targetWidget = wbp and wbp.SPNamedSlot_InGameInfo
  elseif phase == PHASE_PREVIEW then
    targetWidget = wbp and wbp.CliamReward_Refresh
  elseif phase == PHASE_DETAIL then
    targetWidget = wbp and wbp.RewardSettlement
  end
  if targetWidget and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(targetWidget)
  end
end

function c_UMG_IntelCenter_Settlement:_RefreshButtonsByPhase()
  local phase = self._CurrentPhase
  local visibleVis = UE.ESlateVisibility.SelfHitTestInvisible
  local hiddenVis = UE.ESlateVisibility.Collapsed
  if phase == PHASE_INGAME then
    self:SetWidgetLuaBindingValue("Btn_Dark_1_Visibility", hiddenVis)
    self:SetWidgetLuaBindingValue("Btn_Dark_2_Visibility", hiddenVis)
    self:SetWidgetLuaBindingValue("VB_Btn_Currency_Light_Visibility", hiddenVis)
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local locTab = self.ParentSubModule.SubModuleConfig.LocIDTable
  local isFirstWin = sys.IsFirstWin and sys:IsFirstWin() or false
  if phase == PHASE_PREVIEW then
    local maxBoxNum = sys.BoxReward_GetMaxBoxNum and sys:BoxReward_GetMaxBoxNum() or 0
    local hasReward = maxBoxNum > 0
    local showClaimButton
    if self._IsCompleteState then
      local leftLocID = isFirstWin and locTab.BtnLeft_Skip or locTab.BtnLeft_SkipAndExit
      self:SetWidgetLuaBindingValue("Btn_Dark_1_Visibility", visibleVis)
      if leftLocID and leftLocID > 0 then
        self:SetWidgetLuaBindingLocalizedText("Btn_Dark_1_WBPText", leftLocID)
      end
      self:SetWidgetLuaBindingValue("Btn_Dark_2_Visibility", isFirstWin and hiddenVis or visibleVis)
      showClaimButton = true
    else
      self:SetWidgetLuaBindingValue("Btn_Dark_1_Visibility", visibleVis)
      if locTab.BtnRight_Exit and locTab.BtnRight_Exit > 0 then
        self:SetWidgetLuaBindingLocalizedText("Btn_Dark_1_WBPText", locTab.BtnRight_Exit)
      end
      self:SetWidgetLuaBindingValue("Btn_Dark_2_Visibility", visibleVis)
      showClaimButton = hasReward
    end
    if locTab.BtnLeft_Restart and locTab.BtnLeft_Restart > 0 then
      self:SetWidgetLuaBindingLocalizedText("Btn_Dark_2_WBPText", locTab.BtnLeft_Restart)
    end
    self:SetWidgetLuaBindingValue("VB_Btn_Currency_Light_Visibility", showClaimButton and visibleVis or hiddenVis)
    if showClaimButton and locTab.BtnRight_Claim and locTab.BtnRight_Claim > 0 then
      self:SetWidgetLuaBindingLocalizedText("Btn_Currency_Light_WBPText", locTab.BtnRight_Claim)
    end
    showClaimButton = true
    if showClaimButton then
      local staminaCost = sys:BoxReward_GetStaminaCost()
      local sufficient = sys:BoxReward_IsStaminaSufficient()
      local subModuleConfig = self.ParentSubModule.SubModuleConfig
      local costLocID = sufficient and subModuleConfig.LocIDs.Settlement_StaminaCostSufficient or subModuleConfig.LocIDs.Settlement_StaminaCostInsufficient
      if _SP.MultiLanguageManager then
        local CostLocalizedText = _SP.MultiLanguageManager:TryGetLocalizedText(costLocID, nil)
        _SP.Logger.Log("c_UMG_IntelCenter_Settlement:_RefreshButtonsByPhase CurrencyCost_Text_Cost_Text RichText is " .. CostLocalizedText .. " end")
      end
      self:SetWidgetLuaBindingLocalizedText("CurrencyCost_Text_Cost_Text", costLocID, nil, subModuleConfig.StaminaCostRichTextIconID, staminaCost)
    end
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Dark_1_Visibility", visibleVis)
  if locTab.BtnRight_Exit and locTab.BtnRight_Exit > 0 then
    self:SetWidgetLuaBindingLocalizedText("Btn_Dark_1_WBPText", locTab.BtnRight_Exit)
  end
  self:SetWidgetLuaBindingValue("Btn_Dark_2_Visibility", visibleVis)
  if locTab.BtnLeft_Restart and locTab.BtnLeft_Restart > 0 then
    self:SetWidgetLuaBindingLocalizedText("Btn_Dark_2_WBPText", locTab.BtnLeft_Restart)
  end
  self:SetWidgetLuaBindingValue("VB_Btn_Currency_Light_Visibility", hiddenVis)
end

function c_UMG_IntelCenter_Settlement:_DynamicAttachSlots()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local row = sys:GetSettlementSettingRow(sys:GetSettlementSystemFunctionType(), self._IsCompleteState)
  if not row then
    return
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  for _, binding in ipairs(SMC.NamedSlotBindings) do
    self:_AttachOneSlot(binding.Slot, row[binding.Field])
  end
end

function c_UMG_IntelCenter_Settlement:_AttachOneSlot(slotName, childWidgetName)
  if not childWidgetName or "" == childWidgetName then
    return
  end
  if self._AttachedSlotChildren[slotName] == childWidgetName then
    return
  end
  local slotWidget = self.WidgetBP and self.WidgetBP[slotName]
  if not slotWidget then
    _SP.Logger.LogWarn(string.format("[Settlement:_AttachOneSlot] NamedSlot %s not found on WidgetBP", slotName))
    return
  end
  self.ParentSubModule:OpenWidget(childWidgetName)
  local childCtrl = self.ViewModel:GetWidgetLuaObject(childWidgetName)
  if not childCtrl or not childCtrl.WidgetBP then
    _SP.Logger.LogWarn(string.format("[Settlement:_AttachOneSlot] child %s controller / WidgetBP missing", childWidgetName))
    return
  end
  if slotWidget.HasAnyChildren and slotWidget:HasAnyChildren() then
    slotWidget:ClearChildren()
  end
  _SP.UIUtil.AddChildToPanel(slotWidget, self.WidgetBP, self.ControllerID, childCtrl.WidgetBP, childCtrl.ControllerID)
  self._AttachedSlotChildren[slotName] = childWidgetName
end

function c_UMG_IntelCenter_Settlement:_LoadTitleIcon()
  if not self.IconLoader or not self.WidgetBP then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local row = sys:GetSettlementSettingRow(sys:GetSettlementSystemFunctionType(), self._IsCompleteState)
  if not row then
    return
  end
  local path = row.TitleIconPath
  if not path or "" == path then
    return
  end
  if self.WidgetBP.Icon_Title then
    self.IconLoader:LoadIcon(path, self, self._OnLoadTitleIcon, self.WidgetBP.Icon_Title)
  end
  if self.WidgetBP.VFX_Icon_Title then
    self.IconLoader:LoadIcon(path, self, self._OnLoadTitleIcon, self.WidgetBP.VFX_Icon_Title)
  end
end

function c_UMG_IntelCenter_Settlement:_OnLoadTitleIcon(Texture, ImgWidget)
  if Texture and ImgWidget and ImgWidget.SetBrushFromTexture then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_IntelCenter_Settlement:IsCompleteState()
  return self._IsCompleteState == true
end

function c_UMG_IntelCenter_Settlement:BindEvent_Btn_Dark_1_ButtonClickedEvent()
end

function c_UMG_IntelCenter_Settlement:BindEvent_Btn_Dark_2_ButtonClickedEvent()
end

function c_UMG_IntelCenter_Settlement:BindEvent_Btn_Currency_Light_ButtonClickedEvent()
end

function c_UMG_IntelCenter_Settlement:BindEvent_Btn_Close_OnClicked()
  if self._CurrentPhase == PHASE_INGAME then
    self._CurrentPhase = PHASE_PREVIEW
    self:_RefreshUI()
    self:_RefreshPhaseFocus()
    self.WidgetBP.Btn_Currency_Light:SetFocus()
  end
end

function c_UMG_IntelCenter_Settlement:_InitCurrencyWidget()
  if not self.PopupModule then
    return
  end
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group)
  if CurrencyController then
    local sys = self:_GetSettlementSystem()
    if sys and sys.IsGinkgoCafe and sys:IsGinkgoCafe() then
      CurrencyController:SetFeatureKey(self.ParentSubModule.SubModuleConfig.FeatureKeyCoffee)
    else
      CurrencyController:SetFeatureKey(self.ParentSubModule.SubModuleConfig.FeatureKey)
    end
  end
  local StaminaItemID = self:_GetIntelCenterStaminaItemID()
  if not StaminaItemID then
    return
  end
  local CurrencyInfoList = {
    {ItemID = StaminaItemID, bShowAddButton = true}
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_IntelCenter_Settlement:_GetIntelCenterStaminaItemID()
  if not self.IntelCenterModule then
    _SP.Logger.LogWarn("[Settlement] _GetIntelCenterStaminaItemID IntelCenter module is nil")
    return nil
  end
  local id = self.IntelCenterModule:GetStaminaRestoreItemID()
  if not id or id <= 0 then
    _SP.Logger.LogWarn("[Settlement] _GetIntelCenterStaminaItemID StaminaItemID invalid")
    return nil
  end
  return id
end

function c_UMG_IntelCenter_Settlement:_GetCurrencyListWidget()
  if not self.PopupModule then
    return nil
  end
  return self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
end

function c_UMG_IntelCenter_Settlement:_OnClickIntelCenterStamina()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter
  }, "StaminaExchangeUI")
end

return c_UMG_IntelCenter_Settlement
