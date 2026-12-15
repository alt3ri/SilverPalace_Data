local lt_CSM_PUI_WP_BlessCard = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_BlessCard:OnConstruct_Extend(BlessID)
  self.AnnotationIDList = {}
  self.Delegate_CardClickEvent = _SP.DeclarationUtil.LuaDelegate()
  self.SM_WantedPosterGameplay = self:GetOtherSubModule("WantedPosterGameplay")
  if not self.SM_WantedPosterGameplay then
    _SP.Logger.LogError("lt_CSM_PUI_WP_BlessCard:OnConstruct_Extend SM_WantedPosterGameplay is nil pls check")
    return
  end
  if not self.DescBriefHandle then
    self.DescBriefHandle = self.SM_WantedPosterGameplay:RegisterDescBriefChange(self, self.OnBriefDescibeChanged)
  end
  if self.WidgetBP.Button_Click then
    self.Button_Click_OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_Click.OnClicked, self, self.Button_Click_OnButtonClicked)
  end
  if self.WidgetBP.RichTxt_Desc then
    self.HyperLinkHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.RichTxt_Desc.OnHyperLinkClicked, self, self.OnClickedHyperLink)
  end
  if self.WidgetBP.Button_Detail then
    self.OnButton_Detail_OnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_Detail.OnClicked, self, self.OnDetailClicked)
  end
  self:ResetView()
  self:SetIsSelected(false, true)
  self:SetBlessID(BlessID)
end

function lt_CSM_PUI_WP_BlessCard:OnDestruct_Extend()
  self:UnRegisterCoreTick()
  self.Delegate_CardClickEvent:UnBind()
  if self.Button_Click_OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Button_Click_OnButtonClickedHandle)
    self.Button_Click_OnButtonClickedHandle = nil
  end
  if self.HyperLinkHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HyperLinkHandle)
    self.HyperLinkHandle = nil
  end
  if self.OnButton_Detail_OnClickedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnButton_Detail_OnClickedHandle)
    self.OnButton_Detail_OnClickedHandle = nil
  end
  if self.SM_WantedPosterGameplay and self.DescBriefHandle then
    self.SM_WantedPosterGameplay:UnRegisterDescBriefChange(self.DescBriefHandle)
    self.DescBriefHandle = nil
  end
  if self.CardSlotInfo then
    if self.CardSlotInfo.Delegate then
      if self.QuickNumPressHandleID then
        self.CardSlotInfo.Delegate:UnRegister(self.QuickNumPressHandleID)
        self.QuickNumPressHandleID = nil
      end
    else
      _SP.Logger.LogError("lt_CSM_PUI_WP_BlessCard:OnDestruct_Extend CardSlotInfo.Delegate is nil pls check")
    end
  end
end

function lt_CSM_PUI_WP_BlessCard:SetCardSlotInfo(CardSlotInfo)
  self.CardSlotInfo = CardSlotInfo
  local SlotIndex = CardSlotInfo.SlotIndex
  local KeyStr = "<img id=\"%s\"/>"
  local NumStrs = {
    [1] = "One",
    [2] = "Two",
    [3] = "Three"
  }
  self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_InputPrompt:WBPSetText(string.format(KeyStr, NumStrs[SlotIndex]))
  local Delegate = CardSlotInfo.Delegate
  if Delegate then
    self.QuickNumPressHandleID = Delegate:Register(self, self.OnKeyboardNumClicked)
  else
    _SP.Logger.LogError("lt_CSM_PUI_WP_BlessCard:RegistBlessQuick Delegate is nil pls check")
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function lt_CSM_PUI_WP_BlessCard:UpdateDesc(BlessUIConfig)
  if not self.BlessID then
    _SP.Logger.LogError("lt_CSM_PUI_WP_BlessCard:UpdateDesc BlessID is nil pls check")
    return
  end
  BlessUIConfig = BlessUIConfig or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, self.BlessID)
  local DescID = -1
  local DescValueTbl = {}
  if BlessUIConfig then
    DescID = BlessUIConfig.Desc
    DescValueTbl = BlessUIConfig.DescValue
  end
  local bBriefDescEnable = false
  if self.SM_WantedPosterGameplay then
    bBriefDescEnable = self.SM_WantedPosterGameplay:IsBlessDescBriefEnable()
  end
  if bBriefDescEnable then
    if not BlessUIConfig.BriefDesc then
      _SP.Logger.LogError("lt_CSM_PUI_WP_BlessCard:UpdateDesc BlessUIConfig.BriefDesc is nil pls check")
      return
    end
    DescID = BlessUIConfig.BriefDesc
  end
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(DescID)
  if DescValueTbl and #DescValueTbl > 0 then
    DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValueTbl))
  end
  local PopupLinkText = _SP.UIUtil.FormatAnnotation_PopupLink(DescText)
  if self.WidgetBP.RichTxt_Desc then
    self.WidgetBP.RichTxt_Desc:SetText(_SP.RichTextUtil.TryRichTextConversation(PopupLinkText))
  end
end

function lt_CSM_PUI_WP_BlessCard:SetBlessID(BlessID)
  if not BlessID then
    return
  end
  self.BlessID = BlessID
  self:InitBond()
  self:InitQuality()
  local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, self.BlessID)
  local NameID = -1
  local MainIconID = 1
  local SubIconID = 1
  if BlessUIConfig then
    NameID = BlessUIConfig.Name
    MainIconID = BlessUIConfig.MainIconId
    SubIconID = BlessUIConfig.SubIconId
  end
  local NameText = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
  if self.WidgetBP.Text_Name then
    self.WidgetBP.Text_Name:SetText(NameText)
  end
  self.BlessUIConfig = BlessUIConfig
  self:UpdateDesc(BlessUIConfig)
  local MainIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, MainIconID)
  local SubIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, SubIconID)
  if MainIconConfig and MainIconConfig.IconPath and self.WidgetBP.UMG_BlessIcon then
    self:LoadIcon(MainIconConfig.IconPath, self, self.OnLoadedIcon, self.WidgetBP.UMG_BlessIcon.img_icon)
  end
  if SubIconConfig and SubIconConfig.IconPath and self.WidgetBP.UMG_BlessIcon and self.WidgetBP.UMG_BlessIcon.img_effect then
    self:LoadIcon(SubIconConfig.IconPath, self, self.OnLoadedIcon, self.WidgetBP.UMG_BlessIcon.img_effect)
    self.WidgetBP.UMG_BlessIcon.img_effect:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif self.WidgetBP.UMG_BlessIcon and self.WidgetBP.UMG_BlessIcon.img_effect then
    self.WidgetBP.UMG_BlessIcon.img_effect:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.InputPrompt then
    local DetailText = _SP.MultiLanguageManager:GetLanguageTransData(1910000168)
    local DetailButtonText = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000001009))
    if self.WidgetBP.InputPrompt.Text_InputPrompt then
      self.WidgetBP.InputPrompt.Text_InputPrompt:SetText(DetailText)
    end
    if self.WidgetBP.InputPrompt.UMG_InputPrompt then
      self.WidgetBP.InputPrompt.UMG_InputPrompt:WBPSetText(DetailButtonText)
    end
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
  self.bRefreshDataNextFrame = false
  self:RefreshDataNextFrame()
end

function lt_CSM_PUI_WP_BlessCard:PlayAnimation(AnimationName, bNoStopAllAnimation)
  if not AnimationName or not self.WidgetBP[AnimationName] then
    _SP.Logger.LogWarn("lt_CSM_PUI_WP_BlessCard:PlayAnimation() - could not find animation %s ", AnimationName)
    return
  end
  if not bNoStopAllAnimation then
    self.WidgetBP:StopAllAnimations()
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP[AnimationName])
end

function lt_CSM_PUI_WP_BlessCard:BindCardClickEvent(LuaObject, Callback, ...)
  if self.WidgetBP.Button_Click then
    self.WidgetBP.Button_Click:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.Delegate_CardClickEvent:Bind(LuaObject, Callback, ...)
end

function lt_CSM_PUI_WP_BlessCard:UnBindCardClickEvent()
  self.Delegate_CardClickEvent:UnBind()
end

function lt_CSM_PUI_WP_BlessCard:SetIsSelected(bIsSelected, bNoAnimation)
  if not self.WidgetBP.Select then
    return
  end
  self.bIsSelected = bIsSelected
  if bIsSelected then
    self.WidgetBP:StopAnimation(self.WidgetBP.Select)
    if bNoAnimation then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, self.WidgetBP.Select:GetEndTime())
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select)
    end
    self:TryCloseAllTips()
  else
    self.WidgetBP:StopAnimation(self.WidgetBP.Select)
    if bNoAnimation then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, self.WidgetBP.Select:GetEndTime(), 1, 1)
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, 0, 1, 1)
    end
  end
  self:CheckDetailPromptOverlayShow()
end

local WantedPosterQualityTypeToBgPath = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = "/Game/UI/Common/Atlas/Icon/Rogue/Blessing/T_Blessing_Bg_Quality06.T_Blessing_Bg_Quality06",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = "/Game/UI/Common/Atlas/Icon/Rogue/Blessing/T_Blessing_Bg_Quality03.T_Blessing_Bg_Quality03",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = "/Game/UI/Common/Atlas/Icon/Rogue/Blessing/T_Blessing_Bg_Quality04.T_Blessing_Bg_Quality04",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = "/Game/UI/Common/Atlas/Icon/Rogue/Blessing/T_Blessing_Bg_Quality05.T_Blessing_Bg_Quality05"
}

function lt_CSM_PUI_WP_BlessCard:OnKeyboardNumClicked(NumIndex)
  if not self.CardSlotInfo then
    _SP.Logger.LogError("lt_CSM_PUI_WP_BlessCard:OnKeyboardNumClicked CardSlotInfo is nil pls check")
    return
  end
  if NumIndex == self.CardSlotInfo.SlotIndex then
    self:Button_Click_OnButtonClicked()
  end
end

function lt_CSM_PUI_WP_BlessCard:OnBriefDescibeChanged()
  self:UpdateDesc(self.BlessUIConfig)
end

function lt_CSM_PUI_WP_BlessCard:InitQuality()
  local QualityType = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue
  local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, self.BlessID)
  if BlessConfig then
    QualityType = BlessConfig.BlessType
  end
  local BgPath = WantedPosterQualityTypeToBgPath[QualityType]
  if BgPath then
    self:LoadIcon(BgPath, self, self.OnLoadedBg)
  end
  local ColorIndex = self:ConvertQualityToColorIndex(QualityType)
  self.WidgetBP:SetCardQualtyColorIndex(ColorIndex)
  self:_ControlGoldVFXShow(QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold)
end

function lt_CSM_PUI_WP_BlessCard:InitBond()
  if not self.WidgetBP.Overlay_BondMain or not self.WidgetBP.Overlay_BondSub then
    return
  end
  local BondIDList = {}
  local BondInfoList = self:GetBondInfoListByBlessID(self.BlessID)
  if BondInfoList then
    for _, BondInfo in pairs(BondInfoList) do
      BondIDList[#BondIDList + 1] = BondInfo.ID
    end
  end
  if 0 == #BondIDList then
    self.WidgetBP.Overlay_BondMain:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_BondSub:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local MainBondID = BondIDList[1]
  local SubBondID = BondIDList[2]
  if MainBondID then
    local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, MainBondID)
    if IconConfig and IconConfig.IconPath then
      self:LoadIcon(IconConfig.IconPath, self, self.OnLoadedIcon, self.WidgetBP.Img_Bond_Main)
    end
    self.WidgetBP.Overlay_BondMain:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Overlay_BondMain:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if SubBondID then
    local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, SubBondID)
    if IconConfig and IconConfig.IconPath then
      self:LoadIcon(IconConfig.IconPath, self, self.OnLoadedIcon, self.WidgetBP.Img_Bond_Sub)
    end
    self.WidgetBP.Overlay_BondSub:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Overlay_BondSub:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_PUI_WP_BlessCard:OnLoadedIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function lt_CSM_PUI_WP_BlessCard:OnLoadedBg(Texture)
  if not Texture then
    return
  end
  self.WidgetBP:SetBgImage(Texture)
end

function lt_CSM_PUI_WP_BlessCard:Button_Click_OnButtonClicked()
  self.Delegate_CardClickEvent:ExecuteIfBind()
end

function lt_CSM_PUI_WP_BlessCard:OnClickedHyperLink(DelegateID, HyperLinkContent)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false)
    return
  end
end

function lt_CSM_PUI_WP_BlessCard:GetBondInfoListByBlessID(BlessID)
  if not BlessID then
    return nil
  end
  local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessID)
  if BlessConfig and BlessConfig.Bond then
    local BondInfoList = {}
    local BondList = BlessConfig.Bond
    for _, BondLine in pairs(BondList) do
      local Array = _SP.SPUtil.split(tostring(BondLine), "=")
      local BondInfo = {}
      BondInfo.ID = tonumber(Array[1]) or 1
      BondInfo.BondPoint = tonumber(Array[2]) or 1
      BondInfoList[#BondInfoList + 1] = BondInfo
    end
    return BondInfoList
  end
  return nil
end

function lt_CSM_PUI_WP_BlessCard:ConvertQualityToColorIndex(WantedPosterQualityType)
  if WantedPosterQualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
    return 5
  elseif WantedPosterQualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
    return 2
  elseif WantedPosterQualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
    return 3
  elseif WantedPosterQualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
    return 4
  end
  return 0
end

function lt_CSM_PUI_WP_BlessCard:ResetView()
  if self.WidgetBP.Button_Click then
    self.WidgetBP.Button_Click:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.Reset then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Reset)
  end
end

function lt_CSM_PUI_WP_BlessCard:InitDetailTipList()
  self.AnnotationIDList = {}
  if self.WidgetBP.RichTxt_Desc and self.WidgetBP.RichTxt_Desc.HyperlinkDatas then
    local HyperlinkDatas = self.WidgetBP.RichTxt_Desc.HyperlinkDatas:ToTable()
    if HyperlinkDatas then
      for _, HyperlinkData in pairs(HyperlinkDatas) do
        local LinkID = tonumber(HyperlinkData.LinkID)
        if LinkID then
          self.AnnotationIDList[#self.AnnotationIDList + 1] = LinkID
        end
      end
    end
  end
end

function lt_CSM_PUI_WP_BlessCard:CanShowDetailTip()
  return self.AnnotationIDList and #self.AnnotationIDList > 0
end

function lt_CSM_PUI_WP_BlessCard:OnDetailClicked()
  if self:CanShowDetailTip() then
    local Params = {}
    for _, AnnotationID in pairs(self.AnnotationIDList) do
      Params[#Params + 1] = {ID = AnnotationID}
    end
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false)
  end
end

function lt_CSM_PUI_WP_BlessCard:RefreshDataNextFrame()
  self.bRefreshDataNextFrame = true
  self:RegisterCoreTick()
end

function lt_CSM_PUI_WP_BlessCard:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function lt_CSM_PUI_WP_BlessCard:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function lt_CSM_PUI_WP_BlessCard:OnCoreTick(DeltaTime)
  if self.bRefreshDataNextFrame then
    self.bRefreshDataNextFrame = false
    self:RefreshData()
    self:UnRegisterCoreTick()
  end
end

function lt_CSM_PUI_WP_BlessCard:RefreshData()
  self:InitDetailTipList()
  if self.WidgetBP.Scroll_Desc and self.WidgetBP.Scroll_Desc:GetScrollOffsetOfEnd() > 0 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  end
  self:CheckDetailPromptOverlayShow()
end

function lt_CSM_PUI_WP_BlessCard:ResetCardShow()
  self:ControlNumPromptVisi(false)
end

function lt_CSM_PUI_WP_BlessCard:SetDisableDetailPromptOverlayShowAndCheck(bDisableDetailShowAndbCheck)
  self.bDisableDetailShowAndbCheck = bDisableDetailShowAndbCheck
  if bDisableDetailShowAndbCheck then
    self:ControlDetailPromptOverlayShow(false)
  end
end

function lt_CSM_PUI_WP_BlessCard:CheckDetailPromptOverlayShow()
  if self.bDisableDetailShowAndbCheck then
    return
  end
  if self:CanShowDetailTip() then
    if self.CardSlotInfo then
      self:ControlDetailPromptOverlayShow(self.bIsSelected)
      return
    end
    self:ControlDetailPromptOverlayShow(true)
  else
    self:ControlDetailPromptOverlayShow(false)
  end
end

function lt_CSM_PUI_WP_BlessCard:ControlNumPromptVisi(bShow)
  self.WidgetBP.UMG_InputPrompt:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function lt_CSM_PUI_WP_BlessCard:ControlDetailPromptOverlayShow(bShow)
  if self.WidgetBP.Overlay_Input then
    self.WidgetBP.Overlay_Input:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_PUI_WP_BlessCard:_ControlGoldVFXShow(bShow)
  if self.WidgetBP.VX_Glod then
    self.WidgetBP.VX_Glod:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.VX_Glod_2 then
    self.WidgetBP.VX_Glod_2:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_PUI_WP_BlessCard:OnInputDeviceChanged(InputDeviceType)
  if 1 == InputDeviceType then
    self:ControlNumPromptVisi(true)
  else
    self:ControlNumPromptVisi(false)
  end
end

function lt_CSM_PUI_WP_BlessCard:TryCloseAllTips()
  local tipsModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if nil ~= tipsModule then
    tipsModule:CloseFloatingWindow()
  end
end

return lt_CSM_PUI_WP_BlessCard
