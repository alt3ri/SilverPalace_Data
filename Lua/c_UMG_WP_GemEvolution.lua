local c_UMG_WP_GemEvolution = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemEvolution:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_GemCombine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Tips_Text_Tip_Text = ""
  self.WidgetBinding.SizeBox_GemCombine_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Tip_Text", 1910000275)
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
  self.TargetCardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_GemCard_Target)
  self.SourceCardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_GemCard_Source)
  if self.PlatformUIModule then
    self.HeroGemSlotGroupController = self.PlatformUIModule:GetWidgetController("WantedPoster_HeroGemGroup", self.WidgetBP.HilbertGroup)
  end
end

function c_UMG_WP_GemEvolution:OnUnInitialize()
  self:UnRegisterLuaCoreTick()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle)
  self:ClearDataInfoList()
  if self.HeroGemSlotGroupController then
    self.HeroGemSlotGroupController:Release()
    self.HeroGemSlotGroupController = nil
  end
end

function c_UMG_WP_GemEvolution:OnShow()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_WP_GemEvolution:OnHidden()
  self:UnRegisterLuaCoreTick()
end

function c_UMG_WP_GemEvolution:Open(Info)
  self:ClearDataInfoList()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_Fly:DeactivateSystem()
  end
  self.CurProgress = self.EProgress.Select
  self.CurSelectEntryIndex = nil
  for SourceID, TargetID in pairs(Info) do
    local DataInfo = {
      SourceID = SourceID,
      TargetID = TargetID,
      bIsSelected = false,
      EntryController = nil
    }
    self.DataInfoList[#self.DataInfoList + 1] = DataInfo
  end
  table.sort(self.DataInfoList, function(a, b)
    return a.SourceID < b.SourceID
  end)
  if self.TargetCardController then
    self.TargetCardController:ResetView()
    self.TargetCardController:PlayAnimation("Choose_In")
    self.TargetCardController:ControlFlipBtnShow(true)
    self.TargetCardController:ControlDetailPromptOverlayShow(true)
  end
  if self.SourceCardController then
    self.SourceCardController:ResetView()
    self.SourceCardController:PlayAnimation("Choose_In")
    self.TargetCardController:ControlFlipBtnShow(false)
  end
  self:SelectEntry(1, true)
  self:InitView()
end

function c_UMG_WP_GemEvolution:InitView()
  if 1 == #self.DataInfoList then
    self.WidgetBinding.SizeBox_GemCombine_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.UniFallView:BP_ResetItems(0)
  else
    self.WidgetBinding.SizeBox_GemCombine_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.UniFallView:BP_ResetItems(#self.DataInfoList)
  end
end

function c_UMG_WP_GemEvolution:ClearDataInfoList()
  for _, DataInfo in pairs(self.DataInfoList) do
    if DataInfo.EntryController then
      DataInfo.EntryController:Release()
      DataInfo.EntryController = nil
    end
  end
  self.DataInfoList = {}
end

function c_UMG_WP_GemEvolution:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local DataInfo = self.DataInfoList[Index]
  if not DataInfo then
    return
  end
  if self.PlatformUIModule then
    local GemInfoList = {
      {
        GemID = DataInfo.SourceID
      },
      {
        GemID = DataInfo.TargetID
      }
    }
    local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_GemItemList_Slot", Widget, GemInfoList)
    if EntryController then
      EntryController:BindClickEvent(self, self.SelectEntry, Index)
      EntryController:SetIsSelected(DataInfo.bIsSelected)
      DataInfo.EntryController = EntryController
    end
  end
end

function c_UMG_WP_GemEvolution:OnEntryReleased(DelegateID, Index, Widget)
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

function c_UMG_WP_GemEvolution:SelectEntry(EntryIndex, bNoAnimation)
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
        self.HeroGemSlotGroupController:SetGemPreviewByGemID(DataInfo.SourceID)
      end
    end
    self:UpdateCardView(bNoAnimation)
    self.ParentSubModule:SetConfirmButtonDisable(false)
  else
    self.ParentSubModule:SetConfirmButtonDisable(true)
  end
end

function c_UMG_WP_GemEvolution:UpdateCardView(bNoAnimation)
  if not self.CurSelectEntryIndex then
    return
  end
  local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
  if not (DataInfo and self.SourceCardController) or not self.TargetCardController then
    return
  end
  local SourceGemID = DataInfo.SourceID
  local GemData_Source = {GemID = SourceGemID}
  local GemData_Target = {
    GemID = DataInfo.TargetID,
    bShowTag = true
  }
  self.SourceCardController:SetGemData(GemData_Source)
  self.SourceCardController:SetDisableDetailPromptOverlayShowAndCheck(true)
  self.TargetCardController:SetGemData(GemData_Target, true, true)
  self.TargetCardController:ControlMainLinkShow(false)
  self.TargetCardController:ReturnMainCard()
  if not bNoAnimation then
    self.SourceCardController:PlayAnimation("Switch_In", true)
    self.TargetCardController:PlayAnimation("Switch_In", true)
  end
end

function c_UMG_WP_GemEvolution:GetCurSelectDataID()
  if not self.CurSelectEntryIndex then
    return nil
  end
  local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
  if DataInfo then
    return DataInfo.SourceID
  end
end

function c_UMG_WP_GemEvolution:OnReceivedResult(InSlotLevel)
  if self.CurProgress ~= self.EProgress.Select or not self.TargetCardController then
    return
  end
  self.CurProgress = self.EProgress.Animation
  self.ParentSubModule:HideButton()
  self.InSlotLevel = InSlotLevel
  if self.SourceCardController then
    self.SourceCardController:ReturnMainCard()
    self.SourceCardController:PlayAnimation("EvolveOut")
  end
  if self.WidgetBinding.SizeBox_GemCombine_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    self:PlayAnimation("Evolve_In")
  else
    self:PlayAnimation("Evolve_In_Short")
  end
  self.TargetCardController:ReturnMainCard()
  self.TargetCardController:PlayAnimation("Evolve_In", true, self, self.Card_Evolve_In_OnAnimationEnd)
end

function c_UMG_WP_GemEvolution:Card_Evolve_In_OnAnimationEnd()
  if not self.InSlotLevel then
    self:PlayNsAnimation()
    return
  end
  self:PlaySlotAnimation(self.InSlotLevel)
end

function c_UMG_WP_GemEvolution:PlaySlotAnimation(InSlotLevel)
  if not self.TargetCardController then
    return
  end
  self.CurProgress = self.EProgress.SlotAnimation
  self.TargetCardController:PlaySlotAnimation(InSlotLevel, self, self.OnSlotAnimationEnd)
end

function c_UMG_WP_GemEvolution:OnSlotAnimationEnd()
  self:PlayNsAnimation()
end

function c_UMG_WP_GemEvolution:PlayNsAnimation()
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

function c_UMG_WP_GemEvolution:RegisterLuaCoreTick()
  self:UnRegisterLuaCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function c_UMG_WP_GemEvolution:UnRegisterLuaCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WP_GemEvolution:OnCoreTick(DeltaTime)
  self.Timer_MoveNS:TickEvent(DeltaTime)
  self:UpdateNSPos()
end

function c_UMG_WP_GemEvolution:UpdateNSPos()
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

function c_UMG_WP_GemEvolution:OnMoveNSEnd()
  self:UnRegisterLuaCoreTick()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_Fly:DeactivateSystem()
  end
end

function c_UMG_WP_GemEvolution:Get_Out_OnAnimationEnd()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.Timer_MoveNS:Start(false, self.TimeOfMoveNS)
  self:RegisterLuaCoreTick()
end

function c_UMG_WP_GemEvolution:OnCard_Get_Out_OnAnimationEnd()
  self.WantedPosterGemUISystem:OnDelayEventEnd()
end

return c_UMG_WP_GemEvolution
