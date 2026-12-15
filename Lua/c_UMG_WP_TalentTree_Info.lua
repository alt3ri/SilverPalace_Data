local c_UMG_WP_TalentTree_Info = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local InfoNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_InfoNode")
local UnlockNodeAwardTypeEnum = {
  Gem = 0,
  Bless = 1,
  Relic = 2
}
local AwardConfigList = {
  {
    FieldName = "BlessIDs",
    AwardType = UnlockNodeAwardTypeEnum.Bless,
    TranKey = 1910000070
  },
  {
    FieldName = "RelicIDs",
    AwardType = UnlockNodeAwardTypeEnum.Relic,
    TranKey = 1910000071
  },
  {
    FieldName = "GemIDs",
    AwardType = UnlockNodeAwardTypeEnum.Gem,
    TranKey = 1910000203
  }
}
local AwardControllerNameMap = {
  [UnlockNodeAwardTypeEnum.Bless] = "WantedPoster_BlessItem",
  [UnlockNodeAwardTypeEnum.Relic] = "WantedPoster_RelicItem",
  [UnlockNodeAwardTypeEnum.Gem] = "WantedPoster_GemItem"
}

function c_UMG_WP_TalentTree_Info:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TotalCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActivetedCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnActivate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActBtn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SwitcherNodeItem_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Overlay_CostItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NodeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherNodeBgState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    NodeActiveState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NodeDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentTree_Award_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AwardUnlockTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherAwardLockState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SwitcherAwardBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    MaterialNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Scale_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScaleSlider_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Activate_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Activated_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeSlider_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WPTalentModule = self.ParentSubModule:GetOtherSubModule("WantedPosterTalent")
  if not self.WPTalentModule then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info : WPTalentModule is nil")
    return
  end
  self.WPTalentUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterTalentUI")
  if not self.WPTalentUISystem then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info:OnInitialize() WPTalentUISystem is nil")
    return
  end
  self.TalentNodeState = self.WPTalentUISystem.TalentNodeState
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info:OnInitialize() ItemTableReader is nil")
    return
  end
  self.PopupSystem = self:GetOtherSubModule("Popup")
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info:OnInitialize() PopupSystem is nil")
    return
  end
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not self.PlatformUIModule then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info:OnInitialize() PlatformUIModule is nil")
    return
  end
  self.WPSettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  if not self.WPSettlementModule then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info:OnInitialize() WPSettlementModule is nil")
    return
  end
  self.AwardItemsInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.TalentTree_Award.UniFallView_ItemNew.BP_OnEntryInitialized, self, self.OnAwardItemsInitialized)
  self.AwardItemsReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.TalentTree_Award.UniFallView_ItemNew.BP_OnEntryReleased, self, self.OnAwardItemsReleased)
  self.NodeStateChangeHandle = self.WPTalentModule:RegisterTalentNodeStateDelegate(self, self.NodeStateChangeCallBack)
  self.TalentResetHandle = self.WPTalentModule:RegisterTalentResetDelegate(self, self.TalentResetCallBack)
  self.TalentNodePointHandle = self.WPTalentModule:RegisterTalentNodePointDelegate(self, self.TalentNodePointCallBack)
  self.TalentID = nil
  self.SelectNodeID = nil
  self.ButtonBinds = {}
  self.AwardItems = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.NodeDisplayWidget = InfoNodeController.New(self, self.WidgetBP.TalentTree_Title)
  self:SetWidgetLuaBindingLocalizedText("Btn_Activate_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Activated_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("SizeSlider_UMG_InputPrompt_WBPText", 1000001020)
  self.UMG_WP_TalentTree_Main = self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Main")
  if self.UMG_WP_TalentTree_Main then
    _SP.UIManager:AddSelfFocusObserverView(self.UMG_WP_TalentTree_Main.WidgetBP.CanvasPanel_0, self.WidgetBP.Btn_Activate, self.WidgetBP.Btn_Activated, self.WidgetBP.SizeSlider)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Activate, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Activated, 1, false)
end

function c_UMG_WP_TalentTree_Info:OnUnInitialize()
  if self.NodeStateChangeHandle then
    self.WPTalentModule:UnRegisterTalentNodeStateDelegate(self.NodeStateChangeHandle)
    self.NodeStateChangeHandle = nil
  end
  if self.TalentResetHandle then
    self.WPTalentModule:UnRegisterTalentResetDelegate(self.TalentResetHandle)
    self.TalentResetHandle = nil
  end
  if self.TalentNodePointHandle then
    self.WPTalentModule:UnRegisterTalentNodePointDelegate(self.TalentNodePointHandle)
    self.TalentNodePointHandle = nil
  end
  if self.AwardItemsInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AwardItemsInitHandle)
    self.AwardItemsInitHandle = nil
  end
  if self.AwardItemsReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AwardItemsReleaseHandle)
    self.AwardItemsReleaseHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for Index, _ in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.ButtonBinds = {}
  for _, AwardItem in pairs(self.AwardItems) do
    if AwardItem.EntryController then
      AwardItem.EntryController:Release()
      AwardItem.EntryController = nil
    end
  end
  self.AwardItems = {}
  if self.UMG_WP_TalentTree_Main then
    _SP.UIManager:RemoveSelfFocusObserverView(self.UMG_WP_TalentTree_Main.WidgetBP.CanvasPanel_0, self.WidgetBP.Btn_Activate, self.WidgetBP.Btn_Activated, self.WidgetBP.SizeSlider)
  end
end

function c_UMG_WP_TalentTree_Info:OnShow()
  self.WidgetBinding.MainPanel_Visibility = UE.ESlateVisibility.Collapsed
  self.ShowState = false
  self:SetWidgetLuaBindingLocalizedText("Title_Text", 1910000198)
  self.TalentID = self.WPTalentUISystem:GetTalentID()
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self:UpdateTalentTreeUIInfo()
end

function c_UMG_WP_TalentTree_Info:OnHidden()
  self.WPSettlementModule:CloseAllTips()
end

function c_UMG_WP_TalentTree_Info:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.ButtonBinds[Index] = nil
end

function c_UMG_WP_TalentTree_Info:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_WP_TalentTree_Info:LoadChildWidgetImage(ImagePath, Widget)
  self.IconLoader:LoadIcon(ImagePath, self, self.OnLoadIcon, Widget)
end

function c_UMG_WP_TalentTree_Info:UpdateTalentTreeUIInfo()
  local ActivatedCount, TotalCount = self.WPTalentUISystem:CountTalentNodeStates()
  self.WidgetBinding.ActivetedCount_Text = ActivatedCount
  self.WidgetBinding.TotalCount_Text = TotalCount
  self.WidgetBinding.HorizontalBox_Reset_Visibility = ActivatedCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_WP_TalentTree_Info:ClickSelectNodeInfo()
  self.WPSettlementModule:CloseAllTips()
  self:UpdateSelectNodeInfo()
  if not self.ShowState then
    self.WidgetBinding.MainPanel_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:PlayAnimation("Show_In")
    self.ShowState = true
  end
end

function c_UMG_WP_TalentTree_Info:UpdateSelectNodeInfo()
  local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
  if nil == SelectNodeID then
    return
  end
  local TalentNodeInfo = self.TalentNodeList[SelectNodeID]
  if not TalentNodeInfo then
    return
  end
  local TalentNodeState = self.TalentNodeState
  local TalentNodeName = TalentNodeInfo.TalentNodeName
  self:SetWidgetLuaBindingLocalizedText("NodeTitle_Text", TalentNodeName)
  local NodeState = TalentNodeInfo.NodeState
  if NodeState == TalentNodeState.Lock then
    self:SetWidgetLuaBindingLocalizedText("NodeActiveState_Text", 1910000206)
  elseif NodeState == TalentNodeState.UnLock then
    self:SetWidgetLuaBindingLocalizedText("NodeActiveState_Text", 1910000207)
  elseif NodeState == TalentNodeState.Activated then
    self:SetWidgetLuaBindingLocalizedText("NodeActiveState_Text", 1910000200)
  end
  self.WidgetBinding.SwitcherNodeBgState_ActiveWidgetIndex = NodeState - 1
  self.NodeDisplayWidget:SetNodeDisplay(TalentNodeInfo.IconType, NodeState, TalentNodeInfo.IconPath)
  local DescValue = TalentNodeInfo.DescValue
  local TalentNodeDesc = TalentNodeInfo.TalentNodeDesc
  if TalentNodeDesc and DescValue then
    self:SetWidgetLuaBindingLocalizedText("NodeDesc_Text", TalentNodeDesc, nil, table.unpack(DescValue))
  elseif TalentNodeDesc then
    self:SetWidgetLuaBindingLocalizedText("NodeDesc_Text", TalentNodeDesc)
  else
    self.WidgetBinding.NodeDesc_Text = ""
  end
  local AwardListTypeTranKey
  self.AwardList = {}
  self.AwardType = nil
  for _, AwardConfig in ipairs(AwardConfigList) do
    local AwardIDs = TalentNodeInfo[AwardConfig.FieldName] or {}
    if #AwardIDs > 0 then
      AwardListTypeTranKey = AwardConfig.TranKey
      self.AwardList = AwardIDs
      self.AwardType = AwardConfig.AwardType
    end
  end
  if self.AwardType then
    self.WidgetBinding.TalentTree_Award_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if NodeState == TalentNodeState.Activated then
      self:SetWidgetLuaBindingLocalizedText("AwardUnlockTips_Text", 1910000202, _SP.LocalizeUtil.LocalizeMark(0), AwardListTypeTranKey)
      self.WidgetBinding.SwitcherAwardLockState_ActiveWidgetIndex = 1
      self.WidgetBinding.SwitcherAwardBg_ActiveWidgetIndex = 1
    else
      self:SetWidgetLuaBindingLocalizedText("AwardUnlockTips_Text", 1910000201)
      self.WidgetBinding.SwitcherAwardLockState_ActiveWidgetIndex = 0
      self.WidgetBinding.SwitcherAwardBg_ActiveWidgetIndex = 0
    end
    self.WidgetBP.TalentTree_Award.UniFallView_ItemNew:BP_SetListItems(#self.AwardList)
  else
    self.WidgetBinding.TalentTree_Award_Visibility = UE.ESlateVisibility.Collapsed
  end
  local CurrencyCostID = self.WPTalentUISystem:GetActiveNodeItemID()
  local _, OwnedItemCount = self.WPTalentModule:GetTalentPointsNum(self.TalentID)
  local NodeCostItemCount = TalentNodeInfo.ConsumeItemNum
  local CanAfford = OwnedItemCount >= NodeCostItemCount
  if CanAfford then
    self.WidgetBinding.MaterialNum_Text = NodeCostItemCount
  else
    self.WidgetBinding.MaterialNum_Text = "<CommonItemSmallWarn>" .. NodeCostItemCount .. "</>"
  end
  local ItemData = self.ItemTableReader:GetItemInfoById(CurrencyCostID)
  self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, self.WidgetBP.Image_MaterialIcon)
  self.WidgetBinding.Overlay_CostItem_Visibility = NodeState == TalentNodeState.Activated and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.SelfHitTestInvisible
  if NodeState == TalentNodeState.Lock then
    self.WidgetBinding.ActBtn_ActiveWidgetIndex = 1
    self.ShowToastState = 1
    local UnlockType = TalentNodeInfo.UnlockType
    if 0 == UnlockType then
      self:SetWidgetLuaBindingLocalizedText("BtnActivated_Text", 1910000229)
    elseif 1 == UnlockType then
      self:SetWidgetLuaBindingLocalizedText("BtnActivated_Text", 1910000230)
    end
  elseif NodeState == TalentNodeState.UnLock then
    if CanAfford then
      self.WidgetBinding.ActBtn_ActiveWidgetIndex = 0
      self:SetWidgetLuaBindingLocalizedText("BtnActivate_Text", 1910000199)
    else
      self.WidgetBinding.ActBtn_ActiveWidgetIndex = 1
      self:SetWidgetLuaBindingLocalizedText("BtnActivated_Text", 1910000199)
      self.ShowToastState = 2
    end
  elseif NodeState == TalentNodeState.Activated then
    self.WidgetBinding.ActBtn_ActiveWidgetIndex = 1
    self:SetWidgetLuaBindingLocalizedText("BtnActivated_Text", 1910000200)
    self.ShowToastState = 3
  end
end

function c_UMG_WP_TalentTree_Info:GetTalentNodeNameID(NodeID)
  local TalentNodeInfo = self.TalentNodeList[NodeID]
  return TalentNodeInfo.TalentNodeName
end

function c_UMG_WP_TalentTree_Info:OnAwardItemsInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local AwardID = self.AwardList[TableIndex]
  if not self.AwardItems[TableIndex] then
    self.AwardItems[TableIndex] = {}
  elseif self.AwardItems[TableIndex].EntryController then
    self.AwardItems[TableIndex].EntryController:Release()
    self.AwardItems[TableIndex].EntryController = nil
  end
  local ControllerName = AwardControllerNameMap[self.AwardType]
  if ControllerName then
    local EntryController = self.PlatformUIModule:GetWidgetController(ControllerName, Widget, AwardID)
    if EntryController then
      self.AwardItems[TableIndex].EntryController = EntryController
      EntryController:BindClickEvent(self, self.AwardTip_ButtonClickedEvent, TableIndex)
    end
  end
end

function c_UMG_WP_TalentTree_Info:OnAwardItemsReleased(delegateID, Index, Widget)
  local TableIndex = Index + 1
  local AwardItem = self.AwardItems[TableIndex]
  if not AwardItem then
    return
  end
  if AwardItem.EntryController then
    AwardItem.EntryController:Release()
    AwardItem.EntryController = nil
  end
end

function c_UMG_WP_TalentTree_Info:AwardTip_ButtonClickedEvent(TableIndex)
  local AwardID = self.AwardList and self.AwardList[TableIndex]
  if not AwardID then
    return
  end
  local Widget = self.WidgetBP.TalentTree_Award.UniFallView_ItemNew:GetEntryWidgetFromItem(TableIndex - 1)
  if not Widget then
    return
  end
  if self.AwardType == UnlockNodeAwardTypeEnum.Gem then
    self.WPSettlementModule:ShowGemTips(Widget, AwardID, 1)
  elseif self.AwardType == UnlockNodeAwardTypeEnum.Bless then
    self.WPSettlementModule:ShowBlessTips(Widget, AwardID)
  elseif self.AwardType == UnlockNodeAwardTypeEnum.Relic then
    self.WPSettlementModule:ShowRelicsTips(Widget, AwardID)
  end
end

function c_UMG_WP_TalentTree_Info:PlayFadeInAnim()
  self:PlayAnimation("Fade_In")
end

function c_UMG_WP_TalentTree_Info:Show_Out_OnAnimationEnd()
  self.WidgetBinding.MainPanel_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_WP_TalentTree_Info:NodeStateChangeCallBack(TalentTreeID, NodeID)
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self:UpdateTalentTreeUIInfo()
  self:UpdateSelectNodeInfo()
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1910000251)
  self:PlayAnimation("Anim_Active")
end

function c_UMG_WP_TalentTree_Info:TalentResetCallBack(TalentTreeID)
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self:UpdateTalentTreeUIInfo()
  self:UpdateSelectNodeInfo()
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1910000256)
end

function c_UMG_WP_TalentTree_Info:TalentNodePointCallBack(TalentTreeID, Points)
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self:UpdateSelectNodeInfo()
end

function c_UMG_WP_TalentTree_Info:Activate_ButtonClickedEvent()
  if self.UMG_WP_TalentTree_Main and self.UMG_WP_TalentTree_Main.bActivateAnimPlaying then
    return
  end
  local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
  if SelectNodeID then
    local Result = self.WPTalentModule:ReqActiveTalentNode(SelectNodeID)
    if not Result then
      _SP.Logger.LogWarn(" [WPTalent] c_UMG_WP_TalentTree_Info:BtnActivate_ButtonClickedEvent() ReqActiveTalentNode fail")
    end
  else
    _SP.Logger.LogWarn(" [WPTalent] c_UMG_WP_TalentTree_Info:BtnActivate_ButtonClickedEvent() SelectNodeID is nil NodeID: " .. SelectNodeID)
  end
end

function c_UMG_WP_TalentTree_Info:Activated_ButtonClickedEvent()
  if 1 == self.ShowToastState then
    local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
    if nil == SelectNodeID then
      return
    end
    local TalentNodeInfo = self.TalentNodeList[SelectNodeID]
    if not TalentNodeInfo then
      return
    end
    local UnlockType = TalentNodeInfo.UnlockType or 0
    local DependencyNodeIDs = TalentNodeInfo.DependencyNodeID or {}
    local PreLength = #DependencyNodeIDs
    if 1 == PreLength then
      self.PopupSystem:ShowToastWidgetByID(1910000225, _SP.LocalizeUtil.LocalizeMark(0), self:GetTalentNodeNameID(DependencyNodeIDs[1]))
    elseif 2 == PreLength then
      if 0 == UnlockType then
        self.PopupSystem:ShowToastWidgetByID(1910000226, _SP.LocalizeUtil.LocalizeMark(0, 1), self:GetTalentNodeNameID(DependencyNodeIDs[1]), self:GetTalentNodeNameID(DependencyNodeIDs[2]))
      elseif 1 == UnlockType then
        self.PopupSystem:ShowToastWidgetByID(1910000227, _SP.LocalizeUtil.LocalizeMark(0, 1), self:GetTalentNodeNameID(DependencyNodeIDs[1]), self:GetTalentNodeNameID(DependencyNodeIDs[2]))
      end
    elseif PreLength > 2 then
      local TransList = {}
      local DelimiterText = _SP.MultiLanguageManager:GetLanguageTransData(1910000228)
      for i = 1, PreLength - 1 do
        local NodeID = DependencyNodeIDs[i]
        local NodeNameID = self:GetTalentNodeNameID(NodeID)
        local transStr = _SP.MultiLanguageManager:GetLanguageTransData(NodeNameID)
        if transStr and "" ~= transStr then
          table.insert(TransList, transStr)
        end
      end
      local FinalText = table.concat(TransList, DelimiterText)
      if 0 == UnlockType then
        self.PopupSystem:ShowToastWidgetByID(1910000226, _SP.LocalizeUtil.LocalizeMark(1), FinalText, self:GetTalentNodeNameID(DependencyNodeIDs[PreLength]))
      elseif 1 == UnlockType then
        self.PopupSystem:ShowToastWidgetByID(1910000227, _SP.LocalizeUtil.LocalizeMark(1), FinalText, self:GetTalentNodeNameID(DependencyNodeIDs[PreLength]))
      end
    end
  elseif 2 == self.ShowToastState then
    local CurrencyCostID = self.WPTalentUISystem:GetActiveNodeItemID()
    local ItemData = self.ItemTableReader:GetItemInfoById(CurrencyCostID)
    self.PopupSystem:ShowToastWidgetByID(1910000223, _SP.LocalizeUtil.LocalizeMark(0), ItemData.Name)
  elseif 3 == self.ShowToastState then
    self.PopupSystem:ShowToastWidgetByID(1910000224)
  end
end

function c_UMG_WP_TalentTree_Info:Reset_ButtonClickedEvent()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1910000252)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1910000253)
  args.isNotShowClose = true
  
  function args.confirmCallBack()
    self.WPTalentModule:ReqResetTalent(self.TalentID)
  end
  
  function args.cancelCallBack()
  end
  
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

function c_UMG_WP_TalentTree_Info:UpdateScaleInfo(ScaleValue)
  local fValue = self.WPTalentUISystem:ActualScaleToNormalized(ScaleValue)
  self.WidgetBinding.Scale_Percent = fValue
  self.WidgetBinding.ScaleSlider_Value = fValue
  self.CurrentScaleValue = ScaleValue
  if self.ShowState then
    self:PlayAnimation("Show_Out")
    self.WPSettlementModule:CloseAllTips()
    self.ShowState = false
  end
end

function c_UMG_WP_TalentTree_Info:PlaySliderAudio(fActualScale)
  if self.CurrentScaleValue == nil then
    return
  end
  if fActualScale < self.CurrentScaleValue then
    _SP.AudioUtil.PlayAudioAt2DSync(14002)
  elseif fActualScale > self.CurrentScaleValue then
    _SP.AudioUtil.PlayAudioAt2DSync(14004)
  end
end

function c_UMG_WP_TalentTree_Info:ScaleSlider_OnValueChanged(fValue)
  local fActualScale = self.WPTalentUISystem:NormalizedToActualScale(fValue)
  self:PlaySliderAudio(fActualScale)
  self.CurrentScaleValue = fActualScale
  self.WidgetBinding.Scale_Percent = fValue
  self.WPTalentUISystem:SetScaleValue(self.CurrentScaleValue)
  self:ReturnFocusToTalentTreeMain()
  _SP.Logger.LogWithGFrameNumber("[TalentTree] c_UMG_WP_TalentTree_Info : ScaleSlider_OnValueChanged")
end

function c_UMG_WP_TalentTree_Info:ApplyScaleStep(fNewScale)
  local fCurrentScale = self.CurrentScaleValue or self.WPTalentUISystem.MinScaleValue
  if fNewScale == fCurrentScale then
    return
  end
  self.CurrentScaleValue = fNewScale
  local fSliderValue = self.WPTalentUISystem:ActualScaleToNormalized(fNewScale)
  self.WidgetBinding.Scale_Percent = fSliderValue
  self.WidgetBinding.ScaleSlider_Value = fSliderValue
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.SizeSlider.Slider_Map, fSliderValue)
end

function c_UMG_WP_TalentTree_Info:AddScale_ButtonClickedEvent()
  local fCurrentScale = self.CurrentScaleValue or self.WPTalentUISystem.MinScaleValue
  self:ApplyScaleStep(self.WPTalentUISystem:StepUpScale(fCurrentScale))
end

function c_UMG_WP_TalentTree_Info:SubScale_ButtonClickedEvent()
  local fCurrentScale = self.CurrentScaleValue or self.WPTalentUISystem.MinScaleValue
  self:ApplyScaleStep(self.WPTalentUISystem:StepDownScale(fCurrentScale))
end

function c_UMG_WP_TalentTree_Info:ReturnFocusToTalentTreeMain()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if self.UMG_WP_TalentTree_Main and self.UMG_WP_TalentTree_Main.WidgetBP then
    _SP.UIManager:SwitchFocus(self.UMG_WP_TalentTree_Main.WidgetBP.CanvasPanel_0)
  end
end

return c_UMG_WP_TalentTree_Info
