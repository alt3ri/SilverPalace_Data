local c_UMG_WP_GemLink_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemLink_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Current_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    GemCombination_Remodel_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCombination_Remodel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GemCombination_Smelting_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCombination_Smelting_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Link_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemLink_Tips_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemLink_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Link_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCard_NodeDetails_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GemLinkSys = self:GetSubModuleSystem("GemUpgradeLink")
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not self.PlatformUIModule then
    _SP.Logger.LogError("c_UMG_WP_GemLink_Main:OnInitialize PlatformUIModule is nil pls check")
    return
  end
  self.SourceCardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemCard_Current)
  self.TargetShowController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemCard_Current_1)
  self.TargetCardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemCard_NodeDetails)
  self.bLinkAnimPlaying = false
  self.SourceCardController:SetCardTitle(1910000314)
  self.TargetShowController:SetCardTitle(1910000314)
  self.TargetCardController:SetCardTitle(1910000316)
  local UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if UMG_Common_Top then
    UMG_Common_Top:SetCommonTitle(nil, nil, 1910000313)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text", 1951000002)
  self:SetWidgetLuaBindingLocalizedText("Text_Current_Text", 1910000315)
  self:SetWidgetLuaBindingLocalizedText("GemCombination_Remodel_Text_Title_Text", 1910000317)
  self:SetWidgetLuaBindingLocalizedText("GemCombination_Smelting_Text_Title_Text", 1910000318)
  self:SetWidgetLuaBindingLocalizedText("Btn_Link_WBPText", 1910000312)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Rule_Cell_Text_Info_Text", 1951000002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("Btn_Link_Key_Console_Txt_Key_Text", 1000001001)
  self.OnSelectGemChangedHandle = self.GemLinkSys.SelectGemItemChangedDelegate:Register(self, self.OnSelectGemChanged)
  self.TopGemItemController_Org = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem_Front)
  self.TopGemItemController_Current = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem_Current)
  self.CloseBtnHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup.Btn_ClickArea.OnClicked, self, self.OnCloseBtnClicked)
  self.ECloseBtnType = {Close = 0, Return = 1}
  self.Remodel_CombinationController = {}
  self.Merge_CombinationController = {}
  self:InitCurrency()
end

function c_UMG_WP_GemLink_Main:BindEvent_Btn_Link_ButtonClickedEvent()
  if self.GemLinkSys:IsCurrentDataGemSelected() then
    return
  end
  if self.GemLinkSys then
    self.GemLinkSys:RequestNewGemLinkData()
  end
  self.bLinkAnimPlaying = true
  self.bAnimSwitchInPlaying = true
  self:InitGemUpgradeLinkMainUI()
  self:PlayAnimation("Switch_In")
end

function c_UMG_WP_GemLink_Main:ShowGetGemDataFailed()
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if nil ~= PopupSystem then
    PopupSystem:ShowToastWidgetByID(1910000320)
  end
  self:OnSelectGemChanged()
end

function c_UMG_WP_GemLink_Main:InitGemUpgradeLinkMainUI()
  local GemData = self.GemLinkSys:GetGemLinkData()
  if not GemData then
    _SP.Logger.LogError("c_UMG_WP_GemLink_Main:InitGemUpgradeLinkMainUI GemData is nil pls check")
    return
  end
  self.GemData = GemData
  local UnlockChains = GemData.OrderedEdges
  local ReModelGemDatas = {}
  local MergeGemDatas = {}
  self.RemodelCombinationControllers = {}
  self.MergeCombinationControllers = {}
  self.ReModelGemDatas = ReModelGemDatas
  self.MergeGemDatas = MergeGemDatas
  self.bFirstGemSelected = false
  if GemData.LoadState ~= "Ready" then
    self:ShowGetGemDataFailed()
  else
    for _, GemChainEdgeViewData in pairs(UnlockChains) do
      if GemChainEdgeViewData.EdgeType == "Evolve" then
        ReModelGemDatas[#ReModelGemDatas + 1] = GemChainEdgeViewData
      elseif GemChainEdgeViewData.EdgeType == "Merge" then
        MergeGemDatas[#MergeGemDatas + 1] = GemChainEdgeViewData
      end
    end
    if not ReModelGemDatas[1] and not MergeGemDatas[1] then
      self:OnSelectGemChanged()
    end
  end
  self:UpdateGemListShow()
  self:UpdateTitleGemShow()
  if GemData.CurrentGem then
    self.Current_SourceGemItem = GemData.CurrentGem
    if not self.bAnimSwitchInPlaying then
      self:UpdateSourceGemCardInfo(GemData.CurrentGem)
    end
  end
  local bOrgGemNodeSelected = self.GemLinkSys:IsShowOrgGemData()
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(bOrgGemNodeSelected and self.ECloseBtnType.Close or self.ECloseBtnType.Return)
end

function c_UMG_WP_GemLink_Main:_UpdateCardInfo(CardController, GemChainNodeViewData, bShowMaxLevel)
  if not self.GemLinkSys then
    _SP.Logger.LogError("c_UMG_WP_GemLink_Main:_UpdateCardInfo self.GemLinkSys is nil pls check")
    return
  end
  local GemData = {
    GemID = GemChainNodeViewData.GemID,
    GemLevel = bShowMaxLevel and self.GemLinkSys:GetGemMaxLevelByGemID(GemChainNodeViewData.GemID) or GemChainNodeViewData.GemLevel,
    InBag = GemChainNodeViewData.bOwnedForChainDisplay,
    bShowTag = false,
    ButtonType = 0
  }
  CardController:SetGemData(GemData)
end

function c_UMG_WP_GemLink_Main:UpdateSourceGemCardInfo(GemChainNodeViewData)
  self:_UpdateCardInfo(self.SourceCardController, GemChainNodeViewData)
end

function c_UMG_WP_GemLink_Main:UpdateTitleGemShow()
  local bShowOrgNodeOnly = self.GemLinkSys:IsShowOrgGemData()
  local CurrentGemNodeData = self.GemLinkSys:GetCurrentGemNodeData()
  if not CurrentGemNodeData then
    _SP.Logger.LogError("c_UMG_WP_GemLink_Main:UpdateTitleGemShow CurrentGemNodeData is nil pls check")
    return
  end
  self.TopGemItemController_Current:SetTitleShowGemData(CurrentGemNodeData, true)
  self.TopGemItemController_Current:SetCycleShow(not bShowOrgNodeOnly)
  if bShowOrgNodeOnly then
    self.WidgetBP.Overlay_Front:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local OrgGemNodeData = self.GemLinkSys:GetOrgGemNodeData()
    if not OrgGemNodeData then
      _SP.Logger.LogError("c_UMG_WP_GemLink_Main:UpdateTitleGemShow OrgGemNodeData is nil pls check")
      return
    end
    self.TopGemItemController_Org:SetTitleShowGemData(OrgGemNodeData, false)
    self.WidgetBP.Overlay_Front:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_GemLink_Main:_PlayOtherInstAnim(AnimInst)
  local RemodelAnimArg = {
    WidgetBP = self.WidgetBP.GemCombination_Remodel,
    AnimationName = "Switch_In",
    EventName = nil,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  }
  self:PlayUserWidgetAnimation(RemodelAnimArg)
end

function c_UMG_WP_GemLink_Main:UpdateGemListShow()
  local bHasContent = true
  local UndiscoveredCount = self.GemData.UndiscoveredCount
  self:SetWidgetLuaBindingLocalizedText("GemLink_Tips_Text_Tips_Text", 1910000319, nil, "x" .. tostring(UndiscoveredCount))
  self:SetWidgetLuaBindingLocalizedText("Empty_Text_Tips_Text", 1910000319, nil, "x" .. tostring(UndiscoveredCount))
  local RemodelGemNum = #self.ReModelGemDatas
  local MergeGemNum = #self.MergeGemDatas
  if 0 == RemodelGemNum and 0 == MergeGemNum then
    bHasContent = false
  end
  if bHasContent then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("GemCombination_Remodel_Visibility", RemodelGemNum > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("GemCombination_Smelting_Visibility", MergeGemNum > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("GemLink_Tips_Visibility", UndiscoveredCount and UndiscoveredCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if RemodelGemNum > 0 then
      self:_PlayOtherInstAnim(self.WidgetBP.GemCombination_Remodel)
    end
    if MergeGemNum > 0 then
      self:_PlayOtherInstAnim(self.WidgetBP.GemCombination_Smelting)
    end
  else
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
  end
  self.WidgetBP.GemCombination_Remodel.UniFallView_List:BP_SetListItems(RemodelGemNum)
  self.WidgetBP.GemCombination_Smelting.UniFallView_List:BP_SetListItems(MergeGemNum)
end

function c_UMG_WP_GemLink_Main:InitCurrency()
  local TopInfoControllerController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  local bShowBriefDesc = self.GemLinkSys:GetShowBriefDesc()
  TopInfoControllerController:SetTag_SPNamedSlot_Custom1("Summary_Cell", 1010900106, true == bShowBriefDesc, self, self.OnBriefDescBtnClicked)
  TopInfoControllerController:SetFeatureKey("Gem")
end

function c_UMG_WP_GemLink_Main:OnBriefDescBtnClicked()
  self.GemLinkSys:SwitchDescBrief(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem)
end

function c_UMG_WP_GemLink_Main:OnUnInitialize()
  if self.GemLinkSys and self.OnSelectGemChangedHandle then
    self.GemLinkSys.SelectGemItemChangedDelegate:UnRegister(self.OnSelectGemChangedHandle)
    self.OnSelectGemChangedHandle = nil
  end
  if self.CloseBtnHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CloseBtnHandle)
    self.CloseBtnHandle = nil
  end
end

function c_UMG_WP_GemLink_Main:OnShow()
end

function c_UMG_WP_GemLink_Main:OnHidden()
end

function c_UMG_WP_GemLink_Main:OnSelectGemChanged(GemChainNodeViewData)
  if not GemChainNodeViewData then
    self.WidgetBP.Btn_Link:WBPSetDisable(true)
    self:SetWidgetLuaBindingValue("GemCard_NodeDetails_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local bOtherGemSelected = not self.GemLinkSys:IsCurrentDataGemSelected()
  self:_UpdateCardInfo(self.TargetCardController, GemChainNodeViewData, true)
  self:_UpdateCardInfo(self.TargetShowController, GemChainNodeViewData, true)
  self.WidgetBP.Btn_Link:WBPSetDisable(not bOtherGemSelected)
  self:SetWidgetLuaBindingValue("GemCard_NodeDetails_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_GemLink_Main:OnClickGemItem(GemItemObj)
  if self.CurrentSelectGemItemObj then
    self.CurrentSelectGemItemObj:SetSelected(false)
  end
  self.CurrentSelectGemItemObj = GemItemObj
  GemItemObj:SetSelected(true)
  local GemData = GemItemObj:GetGemData()
  self.GemLinkSys:SelectGemItem(GemData)
end

function c_UMG_WP_GemLink_Main:OnCloseBtnClicked()
  local BtnType = self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup.Type
  if BtnType == self.ECloseBtnType.Close then
    if self.GemLinkSys then
      self.GemLinkSys:TryExitSystem()
    end
  else
    if self.bLinkAnimPlaying == true then
      return
    end
    if self.GemLinkSys then
      local OrgGemNodeData = self.GemLinkSys:GetOrgGemNodeData()
      self.GemLinkSys:SetCurrentSelectGemID(OrgGemNodeData.GemID, true)
      self:InitGemUpgradeLinkMainUI()
      self.bLinkAnimPlaying = true
      self:PlayAnimation("Switch_Out")
    end
  end
end

function c_UMG_WP_GemLink_Main:BindEvent_GemCombination_Remodel_UniFallView_List_BP_OnEntryInitialized(Index, Widget, ControllerID)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  local CombinationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  local LuaIndex = Index + 1
  local GemCombinationData = self.ReModelGemDatas[LuaIndex]
  CombinationController:SetGemByCombinationData(GemCombinationData)
  CombinationController:RegisterClickHandle(self, self.OnClickGemItem)
  self.Remodel_CombinationController[LuaIndex] = CombinationController
  if not self.bFirstGemSelected then
    self.bFirstGemSelected = true
    local FirstGemItem = CombinationController:SelectFirstGem()
    if FirstGemItem and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIManager:SwitchFocus(FirstGemItem.WidgetBP)
    end
  end
end

function c_UMG_WP_GemLink_Main:BindEvent_GemCombination_Smelting_UniFallView_List_BP_OnEntryInitialized(Index, Widget, ControllerID)
  _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  local CombinationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  local LuaIndex = Index + 1
  local GemCombinationData = self.MergeGemDatas[LuaIndex]
  CombinationController:SetGemByCombinationData(GemCombinationData)
  CombinationController:RegisterClickHandle(self, self.OnClickGemItem)
  self.Merge_CombinationController[LuaIndex] = CombinationController
  if not self.bFirstGemSelected then
    self.bFirstGemSelected = true
    CombinationController:SelectFirstGem()
  end
end

function c_UMG_WP_GemLink_Main:BindEvent_GemCombination_Remodel_UniFallView_List_BP_OnEntryReleased(Index, Widget, ControllerID)
  local LuaIndex = Index + 1
  local CombinationController = self.Remodel_CombinationController[LuaIndex]
  if CombinationController then
    CombinationController:ClearClickHandle()
  end
end

function c_UMG_WP_GemLink_Main:BindEvent_GemCombination_Smelting_UniFallView_List_BP_OnEntryReleased(Index, Widget, ControllerID)
  local LuaIndex = Index + 1
  local CombinationController = self.Merge_CombinationController[LuaIndex]
  if CombinationController then
    CombinationController:ClearClickHandle()
  end
end

function c_UMG_WP_GemLink_Main:PlayAnimation(AnimationName)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = AnimationName
  }
  if self[AnimationName .. "_OnAnimationEnd"] then
    Args.LuaObject = self
    Args.Callback = self[AnimationName .. "_OnAnimationEnd"]
  end
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_WP_GemLink_Main:Switch_In_OnAnimationEnd()
  self.bLinkAnimPlaying = false
  self.bAnimSwitchInPlaying = false
  self:UpdateSourceGemCardInfo(self.Current_SourceGemItem)
end

function c_UMG_WP_GemLink_Main:Switch_Out_OnAnimationEnd()
  self.bLinkAnimPlaying = false
end

return c_UMG_WP_GemLink_Main
