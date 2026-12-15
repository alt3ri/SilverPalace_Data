local c_UMG_WP_GemMerge = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemMerge:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Tips_Text_Tip_Text = ""
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Tip_Text", 1910000274)
  self.EProgress = {
    Select = 1,
    SlotAnimation = 2,
    Animation = 3
  }
  self.CurProgress = self.EProgress.Select
  self.DataInfoList = {}
  self.TimeOfMoveNS = 0.33
  self.Timer_MoveNS = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_MoveNS:Bind(self, self.OnMoveNSEnd)
  self.CurSelectEntryIndex = nil
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.WantedPosterGemUISystem = self:GetSubModuleSystem("WantedPosterGemUI")
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.OnEntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.TargetCardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_GemCard)
  if self.PlatformUIModule then
    self.HeroGemSlotGroupController = self.PlatformUIModule:GetWidgetController("WantedPoster_HeroGemGroup", self.WidgetBP.HilbertGroup)
  end
end

function c_UMG_WP_GemMerge:OnUnInitialize()
  self:UnRegisterLuaCoreTick()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle)
  self:ClearDataInfoList()
  if self.HeroGemSlotGroupController then
    self.HeroGemSlotGroupController:Release()
    self.HeroGemSlotGroupController = nil
  end
end

function c_UMG_WP_GemMerge:OnShow()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_WP_GemMerge:OnHidden()
  self:UnRegisterLuaCoreTick()
end

function c_UMG_WP_GemMerge:Open(Info)
  self:ClearDataInfoList()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_Fly:DeactivateSystem()
  end
  self.CurProgress = self.EProgress.Select
  self.CurSelectEntryIndex = nil
  for TargetID, GemData in pairs(Info) do
    local DataInfo = {
      SourceIDList = GemData.material_gem_ids,
      TargetID = TargetID,
      bIsSelected = false,
      EntryController = nil
    }
    self.DataInfoList[#self.DataInfoList + 1] = DataInfo
  end
  if self.TargetCardController then
    self.TargetCardController:ResetView()
    self.TargetCardController:PlayAnimation("Choose_In")
    self.TargetCardController:ControlFlipBtnShow(true)
    self.TargetCardController:ControlDetailPromptOverlayShow(true)
  end
  self:SelectEntry(1, true)
  self:InitView()
end

function c_UMG_WP_GemMerge:InitView()
  self.WidgetBP.UniFallView:BP_ResetItems(#self.DataInfoList)
end

function c_UMG_WP_GemMerge:ClearDataInfoList()
  for _, DataInfo in pairs(self.DataInfoList) do
    if DataInfo.EntryController then
      DataInfo.EntryController:Release()
      DataInfo.EntryController = nil
    end
  end
  self.DataInfoList = {}
end

function c_UMG_WP_GemMerge:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local DataInfo = self.DataInfoList[Index]
  if not DataInfo then
    return
  end
  if self.PlatformUIModule then
    local GemInfoList = {}
    for _, SourceID in pairs(DataInfo.SourceIDList) do
      GemInfoList[#GemInfoList + 1] = {GemID = SourceID}
    end
    GemInfoList[#GemInfoList + 1] = {
      GemID = DataInfo.TargetID
    }
    local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_GemItemList_Slot", Widget, GemInfoList)
    if EntryController then
      EntryController:BindClickEvent(self, self.SelectEntry, Index)
      EntryController:SetIsSelected(DataInfo.bIsSelected)
      DataInfo.EntryController = EntryController
    end
  end
end

function c_UMG_WP_GemMerge:OnEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  local DataInfo = self.DataInfoList[Index]
  if not DataInfo then
    return
  end
  if DataInfo.EntryController then
    DataInfo.EntryController:Release()
    DataInfo.EntryController = nil
  end
end

function c_UMG_WP_GemMerge:SelectEntry(EntryIndex, bNoAnimation)
  if self.CurProgress ~= self.EProgress.Select then
    return
  end
  if self.CurSelectEntryIndex == EntryIndex then
    return
  end
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo then
      DataInfo.bIsSelected = false
      if DataInfo.EntryController then
        DataInfo.EntryController:SetIsSelected(false)
      end
    end
  end
  self.CurSelectEntryIndex = EntryIndex
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo then
      DataInfo.bIsSelected = true
      if DataInfo.EntryController then
        DataInfo.EntryController:SetIsSelected(true)
      end
      if self.HeroGemSlotGroupController then
        self.HeroGemSlotGroupController:SetGemPreviewByGemID(DataInfo.TargetID, true)
      end
    end
    self:UpdateCardView(bNoAnimation)
    self.ParentSubModule:SetConfirmButtonDisable(false)
  else
    self.ParentSubModule:SetConfirmButtonDisable(true)
  end
end

function c_UMG_WP_GemMerge:UpdateCardView(bNoAnimation)
  if not self.CurSelectEntryIndex then
    return
  end
  local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
  if not DataInfo or not self.TargetCardController then
    return
  end
  local TargetGemID = DataInfo.TargetID
  local GemData_Target = {GemID = TargetGemID, bShowTag = true}
  self.TargetCardController:SetGemData(GemData_Target, true, true)
  self.TargetCardController:ControlMainLinkShow(false)
  self.TargetCardController:ControlFlipBtnShow(true)
  self.TargetCardController:ReturnMainCard()
  if not bNoAnimation then
    self.TargetCardController:PlayAnimation("Switch_In", true)
  end
end

function c_UMG_WP_GemMerge:GetCurSelectDataID()
  if not self.CurSelectEntryIndex then
    return nil
  end
  local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
  if DataInfo then
    return DataInfo.TargetID
  end
end

function c_UMG_WP_GemMerge:OnReceivedResult(InSlotLevel)
  if self.CurProgress ~= self.EProgress.Select or not self.TargetCardController then
    return
  end
  self.CurProgress = self.EProgress.Animation
  self.ParentSubModule:HideButton()
  self.InSlotLevel = InSlotLevel
  self:PlayAnimation("Blend_In")
  self.TargetCardController:ReturnMainCard()
  self.TargetCardController:PlayAnimation("Blend_In", true, self, self.Card_Blend_In_OnAnimationEnd)
end

function c_UMG_WP_GemMerge:Card_Blend_In_OnAnimationEnd()
  if not self.InSlotLevel then
    self:PlayNsAnimation()
    return
  end
  self:PlaySlotAnimation(self.InSlotLevel)
end

function c_UMG_WP_GemMerge:PlaySlotAnimation(InSlotLevel)
  if not self.TargetCardController then
    return
  end
  self.CurProgress = self.EProgress.SlotAnimation
  self.TargetCardController:PlaySlotAnimation(InSlotLevel, self, self.OnSlotAnimationEnd)
end

function c_UMG_WP_GemMerge:OnSlotAnimationEnd()
  self:PlayNsAnimation()
end

function c_UMG_WP_GemMerge:PlayNsAnimation()
  if not (self.TargetCardController and self.TargetCardController.WidgetBP.Overlay_Center and self.WidgetBP.NS_Fly and self.HeroGemSlotGroupController) or not self.WidgetBP.CanvasPanel_Main then
    return
  end
  local TargetWidget = self.HeroGemSlotGroupController:GetCurSelectEntryOverlayCenter()
  if not TargetWidget then
    return
  end
  local CardRet, CardStartPos, CardEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(self.TargetCardController.WidgetBP.Overlay_Center, nil, nil)
  local Ret, NsStartPos = UE.USPUIFunctionLibrary.GetWidgetLocalPosFromScreen(self.WidgetBP.CanvasPanel_Main, CardStartPos)
  self.NsStartPos = NsStartPos
  local CardRet, TargetStartPos, TargetEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(TargetWidget, nil, nil)
  local Ret2, NsTargetPos = UE.USPUIFunctionLibrary.GetWidgetLocalPosFromScreen(self.WidgetBP.CanvasPanel_Main, TargetStartPos)
  self.NsTargetPos = NsTargetPos
  UE.USPUIFunctionLibrary.SetCanvasSlotPosition(self.WidgetBP.NS_Fly, self.NsStartPos.X, self.NsStartPos.Y)
  self:PlayAnimation("Get_Out")
  self.HeroGemSlotGroupController:PlayGetOutAnimation()
  self.TargetCardController:PlayAnimation("Get_Out", true, self, self.OnCard_Get_Out_OnAnimationEnd)
end

function c_UMG_WP_GemMerge:RegisterLuaCoreTick()
  self:UnRegisterLuaCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function c_UMG_WP_GemMerge:UnRegisterLuaCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WP_GemMerge:OnCoreTick(DeltaTime)
  self.Timer_MoveNS:TickEvent(DeltaTime)
  self:UpdateNSPos()
end

function c_UMG_WP_GemMerge:UpdateNSPos()
  if not (self.WidgetBP.NS_Fly and self.NsStartPos) or not self.NsTargetPos then
    return
  end
  local Percent = self.Timer_MoveNS:GetTimerPercent()
  local YPercent = Percent
  if self.WidgetBP.Curve_NS_Fly then
    YPercent = self.WidgetBP.Curve_NS_Fly:GetFloatValue(Percent)
  end
  local X = UE.UKismetMathLibrary.Lerp(self.NsStartPos.X, self.NsTargetPos.X, Percent)
  local Y = UE.UKismetMathLibrary.Lerp(self.NsStartPos.Y, self.NsTargetPos.Y, YPercent)
  UE.USPUIFunctionLibrary.SetCanvasSlotPosition(self.WidgetBP.NS_Fly, X, Y)
end

function c_UMG_WP_GemMerge:OnMoveNSEnd()
  self:UnRegisterLuaCoreTick()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_Fly:DeactivateSystem()
  end
end

function c_UMG_WP_GemMerge:Get_Out_OnAnimationEnd()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.Timer_MoveNS:Start(false, self.TimeOfMoveNS)
  self:RegisterLuaCoreTick()
end

function c_UMG_WP_GemMerge:OnCard_Get_Out_OnAnimationEnd()
  self.WantedPosterGemUISystem:OnDelayEventEnd()
end

return c_UMG_WP_GemMerge
