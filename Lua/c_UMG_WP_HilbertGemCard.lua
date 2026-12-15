local StartCallAnims = {
  Flip_In = true,
  Choose_In = false,
  Gain_In = false,
  Preview_In = false
}
local EndCallAnims = {
  Flip_In = true,
  Flip_Out = false,
  Get_In = false,
  EvolveOut = false,
  EvolveIn = false
}
local TimerCallbackAnims = {
  Get_In = true,
  Get_Out = true,
  EvolveOut = true,
  Evolve_In = true,
  Blend_In = true,
  Bonous_In = true
}
local BanFlipAnims = {
  Choose_In = true,
  Gain_In = true,
  Get_In = true,
  Evolve_In = true,
  Blend_In = true,
  Switch_In = true
}
local MaxTagNum = 2
local ButtonType = {
  None = 0,
  Embed = 1,
  Remove = 2,
  Replace = 3
}
local EGemModeType = {
  Normal = 1,
  Evolution = 2,
  Merge = 3
}
local GemModeTypeToBgPathMap = {
  [EGemModeType.Normal] = "/Game/UI/Common/Atlas/Icon/Rogue/Card/T_RogueCard_Bg_00.T_RogueCard_Bg_00",
  [EGemModeType.Evolution] = "/Game/UI/Common/Atlas/Icon/Rogue/Card/T_RogueCard_Bg_02.T_RogueCard_Bg_02",
  [EGemModeType.Merge] = "/Game/UI/Common/Atlas/Icon/Rogue/Card/T_RogueCard_Bg_01.T_RogueCard_Bg_01"
}
local c_UMG_WP_HilbertGemCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_WP_HilbertGemCard:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Flip_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Gem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Flip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Decoration_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_GemBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Input_FocusList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_FocusList_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_FocusList_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_MainLink_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Verso_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Input_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_LinkBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Link_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Bonous_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.HandleList = {}
  self.AnnotationIDList = {}
  self.PlayAnims = {}
  self.Delegate_ButtonClickEvent = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_CardClickEvent = _SP.DeclarationUtil.LuaDelegate()
  self.GemDataSys = self:GetOtherSubModule("WantedPosterGemSystem")
  self.SM_WantedPosterGameplay = self:GetOtherSubModule("WantedPosterGameplay")
  if self.WidgetBP.Text_Equiped then
    self.WidgetBP.Text_Equiped:SetText(self:GetTextUseID(1910000187))
  end
  if self.WidgetBP.SwitchToSlotContent then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.SwitchToSlotContent, self, self.SwitchToSlotContent)
  end
  if self.WidgetBP.Btn_ClickArea then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.OnCardClicked)
  end
  if self.WidgetBP.RichText_Content then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.RichText_Content.OnHyperLinkClicked, self, self.OnClickedHyperLink)
  end
  if self.WidgetBP.Btn_Dark then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Dark.ButtonClickedEvent, self, self.OnBtnClicked)
  end
  if self.WidgetBP.Btn_Light then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Light.ButtonClickedEvent, self, self.OnBtnClicked)
  end
  if self.WidgetBP.Button_Detail then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_Detail.OnClicked, self, self.OnDetailClicked)
  end
  if not self.SM_WantedPosterGameplay then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:InitBriefDesc SM_WantedPosterGameplay is nil pls check")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Key_Flip_WBPText", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Text_InputPrompt_Text", 1910000164)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_FocusList_UMG_InputPrompt_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_FocusList_Text_InputPrompt_Text", 1910000336)
  self:SetWidgetLuaBindingLocalizedText("Text_Bonous_Text", 1910000278)
  self.bRandomRewardShow = false
  self.bEnableBriefDesc = false
  self.bShowMainCard = true
  self:SetEnableBriefDesc(true)
  self:SetIsSelected(false, true)
end

function c_UMG_WP_HilbertGemCard:OnUnInitialize()
  self:UnRegisterCoreTick()
  for _, v in pairs(self.HandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.HandleList = {}
  self.Delegate_ButtonClickEvent:UnBind()
  self.Delegate_CardClickEvent:UnBind()
  self:SetEnableBriefDesc(false)
  if self.bRandomRewardShow then
    self:Destruct_RandomRewardCard()
  end
end

function c_UMG_WP_HilbertGemCard:Destruct_RandomRewardCard()
  if self.GemDataChangedHandleID then
    local GemDataModule = self:GetGemDataModule()
    if not GemDataModule then
      _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:Destruct_RandomRewardCard GemDataModule is nil pls check")
      return
    end
    GemDataModule:UnRegisterGemChainChangedEvent(self.GemDataChangedHandleID)
    self.GemDataChangedHandleID = nil
  end
  if self.CardSlotInfo then
    if self.CardSlotInfo.Delegate then
      if self.QuickNumPressHandleID then
        self.CardSlotInfo.Delegate:UnRegister(self.QuickNumPressHandleID)
        self.QuickNumPressHandleID = nil
      end
    else
      _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:OnDestruct_Extend CardSlotInfo.Delegate is nil pls check")
    end
  end
end

function c_UMG_WP_HilbertGemCard:OnShow()
end

function c_UMG_WP_HilbertGemCard:OnHidden()
end

function c_UMG_WP_HilbertGemCard:SetGemData(GemCardData, bShowFlipInfo, bShowFlipBtn)
  if nil == GemCardData then
    return
  end
  self.GemCardData = GemCardData
  self.GemCardData.bIsNew = self.GemCardData.bIsNew == true
  self.GemCardData.bShowTag = true == self.GemCardData.bShowTag
  self.GemCardData.ButtonType = self.GemCardData.ButtonType or ButtonType.None
  self.GemCardData.InBag = self.GemCardData.InBag or false
  if not self.GemCardData.GemLevel then
    if self.GemDataSys then
      self.GemCardData.GemLevel = self.GemDataSys:GetGemLevel(self.GemCardData.GemID) or 1
    else
      self.GemCardData.GemLevel = 1
    end
  end
  self:ResetView()
  self:UpdataGemDisplay()
  if bShowFlipInfo then
    local GemDataModule = self:GetOtherSubModule("WantedPosterGemSystem")
    if not GemDataModule then
      _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:SetGemData GemDataModule is nil pls check")
      return
    end
    local GemBriefData = GemDataModule:GetGemChainBriefData(GemCardData.GemID)
    local GemChainViewData = GemDataModule:GetGemChainViewData(GemCardData.GemID)
    self:InitFlipCardGemLinkInfo(GemBriefData, GemChainViewData)
  end
  self:ControlFlipBtnShow(bShowFlipBtn)
end

function c_UMG_WP_HilbertGemCard:SetIsSelected(bIsSelected, bNoAnimation)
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
    if self:CanShowFlipBtn() then
      self:ControlFlipBtnShow(true)
    end
    self:TryCloseAllTips()
  else
    self.WidgetBP:StopAnimation(self.WidgetBP.Select)
    self:ControlFlipBtnShow(false)
    self:ReturnMainCard(true)
    if bNoAnimation then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, self.WidgetBP.Select:GetEndTime(), 1, 1)
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, 0, 1, 1)
    end
  end
  self:SetWidgetLuaBindingValue("Button_MainLink_Visibility", bIsSelected and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:CheckDetailPromptOverlayShow()
end

function c_UMG_WP_HilbertGemCard:PlayAnimation(AnimationName, bNoStopAllAnimation, Obj, Callback)
  if not AnimationName or not self.WidgetBP[AnimationName] then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:PlayAnimation() - could not find animation %s ", AnimationName)
    return
  end
  self:_AnimPlayStartCallback(AnimationName)
  if not bNoStopAllAnimation then
    _SP.Logger.Log("c_UMG_WP_HilbertGemCard:PlayAnimation() StopAllAnimation ")
    for AnimName, _ in pairs(self.PlayAnims) do
      self:StopAnimation(AnimName)
    end
    self.PlayAnims = {}
  end
  self.PlayAnims[AnimationName] = true
  
  local function AnimCallback()
    self.PlayAnims[AnimationName] = nil
    _SP.Logger.Log("c_UMG_WP_HilbertGemCard:PlayAnimation FinishCallback Start %s %s", tostring(EndCallAnims[AnimationName]), AnimationName)
    self:_AnimPlayFinishedCallback(AnimationName)
    if Obj and Callback then
      _SP.Logger.Log("c_UMG_WP_HilbertGemCard:PlayAnimation Callback_+_+_")
      Callback(Obj)
    end
    _SP.Logger.Log("c_UMG_WP_HilbertGemCard:PlayAnimation FinishCallback Success ++++ %s %s", tostring(EndCallAnims[AnimationName]), AnimationName)
  end
  
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = AnimationName,
    LuaObject = self,
    Callback = AnimCallback,
    bReceiveEndByTimer = TimerCallbackAnims[AnimationName]
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_WP_HilbertGemCard:SetLevelText(InLevel, ToLevel)
  if not (self.WidgetBP.Img_Arrow and self.WidgetBP.Text_Level_Next and self.WidgetBP.RichText_Progress and self.WidgetBP.Text_Level_Cur) or not self.WidgetBP.Text_Level then
    return
  end
  if not self.GemDataConfig then
    return
  end
  if 0 == InLevel then
    self.WidgetBP.Text_Level_Cur:SetVisibility(UE.ESlateVisibility.Collapsed)
    if ToLevel then
      self.WidgetBP.Text_Level:SetText(self:GetTextUseID(1910000191, ToLevel))
    end
  else
    self.WidgetBP.Text_Level_Cur:SetText(self:GetTextUseID(1910000191, InLevel))
    self.WidgetBP.Text_Level_Cur:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Level:SetText(self:GetTextUseID(1910000191, InLevel))
  end
  if not ToLevel then
    if InLevel == self.GemDataConfig.MaxLevel then
      self.WidgetBP.RichText_Progress:SetText(self:GetTextUseID(1910000301))
    else
      self.WidgetBP.RichText_Progress:SetText(tostring(InLevel) .. "/" .. tostring(self.GemDataConfig.MaxLevel))
    end
    self.WidgetBP.Img_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Text_Level_Next:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.RichText_Progress:SetText("<Character_Weapon_SkillDetail>" .. tostring(ToLevel) .. "</>/" .. tostring(self.GemDataConfig.MaxLevel))
    if 0 == InLevel then
      self.WidgetBP.Img_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP.Img_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.WidgetBP.Text_Level_Next:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Level_Next:SetText(self:GetTextUseID(1910000191, ToLevel))
  end
end

function c_UMG_WP_HilbertGemCard:BindButtonClickEvent(LuaObject, CallBack, ...)
  self.Delegate_ButtonClickEvent:Bind(LuaObject, CallBack, ...)
end

function c_UMG_WP_HilbertGemCard:UnBindButtonClickEvent()
  self.Delegate_ButtonClickEvent:UnBind()
end

function c_UMG_WP_HilbertGemCard:BindCardClickEvent(LuaObject, CallBack, ...)
  if self.WidgetBP.Btn_ClickArea then
    self.WidgetBP.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.Delegate_CardClickEvent:Bind(LuaObject, CallBack, ...)
end

function c_UMG_WP_HilbertGemCard:UnBindCardClickEvent()
  self.Delegate_CardClickEvent:UnBind()
end

function c_UMG_WP_HilbertGemCard:UpdateTag()
  if not (self.WidgetBP.NewTag and self.WidgetBP.NewTag.Text_CornerTag) or not self.WidgetBP.NewTag.Img_Bg then
    return
  end
  if not self.GemCardData or not self.GemDataConfig then
    return
  end
  if not self.GemCardData.bIsNew and not self.GemCardData.bShowTag then
    self.WidgetBP.NewTag:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local BgColorList = {}
  local TextColorList = {}
  if self.WidgetBP.NewTag.ImgBgColor and self.WidgetBP.NewTag.TextColor then
    BgColorList = self.WidgetBP.NewTag.ImgBgColor:ToTable() or {}
    TextColorList = self.WidgetBP.NewTag.TextColor:ToTable() or {}
  end
  local BgColor
  local TextColor = TextColorList[4]
  if self.GemCardData.bIsNew then
    self.WidgetBP.NewTag.Text_CornerTag:SetText(self:GetTextUseID(1910000271))
    BgColor = BgColorList[7]
    TextColor = TextColorList[7]
  end
  if self.GemCardData.bShowTag then
    if self.GemDataConfig.GemModeType == EGemModeType.Evolution then
      self.WidgetBP.NewTag.Text_CornerTag:SetText(self:GetTextUseID(1910000272))
      BgColor = BgColorList[5]
      TextColor = TextColorList[5]
    elseif self.GemDataConfig.GemModeType == EGemModeType.Merge then
      self.WidgetBP.NewTag.Text_CornerTag:SetText(self:GetTextUseID(1910000273))
      BgColor = BgColorList[6]
      TextColor = TextColorList[6]
    end
  end
  if TextColor then
    self.WidgetBP.NewTag.Text_CornerTag:SetColorAndOpacity(TextColor)
  end
  if BgColor then
    self.WidgetBP.NewTag.Img_Bg:SetColorAndOpacity(BgColor)
  end
  self.WidgetBP.NewTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_HilbertGemCard:UpdateButtonType()
  if not self.WidgetBP.Btn_Dark or not self.WidgetBP.Btn_Light then
    return
  end
  if self.GemCardData.ButtonType == ButtonType.None then
    self.WidgetBP.Btn_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif self.GemCardData.ButtonType == ButtonType.Remove then
    self.WidgetBP.Btn_Dark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Btn_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.WidgetBP.Btn_Dark.Text_Info then
      self.WidgetBP.Btn_Dark.Text_Info:SetText(self:GetTextUseID(1910000189))
    end
  elseif self.GemCardData.ButtonType == ButtonType.Embed then
    self.WidgetBP.Btn_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Light:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.Btn_Light.Text_Info then
      self.WidgetBP.Btn_Light.Text_Info:SetText(self:GetTextUseID(1910000188))
    end
  elseif self.GemCardData.ButtonType == ButtonType.Replace then
    self.WidgetBP.Btn_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Light:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.Btn_Light.Text_Info then
      self.WidgetBP.Btn_Light.Text_Info:SetText(self:GetTextUseID(1910000190))
    end
  end
end

function c_UMG_WP_HilbertGemCard:UpdateGemModeType()
  if not self.WidgetBP.Image_Card or not self.GemDataConfig then
    return
  end
  local BgPath = GemModeTypeToBgPathMap[self.GemDataConfig.GemModeType]
  if BgPath then
    self:LoadIcon(BgPath, self, self.OnLoadedBg)
  end
end

function c_UMG_WP_HilbertGemCard:UpdataGemDisplay()
  if not self.GemCardData then
    return
  end
  if self.GemCardData.GemID == nil then
    return
  end
  self.GemDataConfig = self:GetGemDataConfigByIDAndLevel(self.GemCardData.GemID, self:GetShowGemLevel())
  if not self.GemDataConfig then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard:UpdataGemDisplay: Gem Config not found for id = %s %s", tostring(self.GemCardData.GemID), tostring(self:GetShowGemLevel()))
    return
  end
  if self.GemDataConfig.GemIcon then
    self:LoadIcon(self.GemDataConfig.GemIcon, self, self.OnLoadedIcon, self.WidgetBP.Img_Activator)
  end
  self:SetLevelText(self.GemCardData.GemLevel, self.GemCardData.UpToLevel)
  self:UpdateTag()
  self:UpdateGemModeType()
  if self.WidgetBP.Text_Name then
    self.WidgetBP.Text_Name:SetText(self:GetTextUseID(self.GemDataConfig.Name))
  end
  if self.WidgetBP.Text_Desc then
    self.WidgetBP.Text_Desc:SetText(self:GetTextUseID(self.GemDataConfig.Name))
  end
  if self.WidgetBP.Text_Cost then
    self.WidgetBP.Text_Cost:SetText(self:GetTextUseID(1910000208, self.GemDataConfig.Cost))
    self:SetWidgetLuaBindingValue("Overlay_Cost_Visibility", 0 == tonumber(self.GemDataConfig.Cost) and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.RichText_Content then
    self.WidgetBP.RichText_Content:SetText(self:GetDesc(self.GemCardData.GemID, self:GetShowGemLevel()))
  end
  for i = 1, MaxTagNum do
    local Widget = self.WidgetBP["Label_" .. tostring(i)]
    if Widget and Widget.Text_Name then
      if self.GemDataConfig.LabelList[i] then
        Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Text_Name:SetText(self:GetTextUseID(self.GemDataConfig.LabelList[i]))
      else
        Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  if self.WidgetBP.Panel_Equiped then
    self.WidgetBP.Panel_Equiped:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.GemCardData.InBag and self.GemDataSys then
      local HeroIndex = self.GemDataSys:GetGemInBag(self.GemCardData.GemID)
      if HeroIndex and 0 ~= HeroIndex then
        self.WidgetBP.Panel_Equiped:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
  if self.GemCardData.InBag then
    if self.WidgetBP.Img_CardBg then
      self.WidgetBP.Img_CardBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif self.WidgetBP.Img_CardBg then
    self.WidgetBP.Img_CardBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.Scroll_Text then
    self.WidgetBP.Scroll_Text:ScrollToStart()
  end
  self.bRefreshDataNextFrame = false
  self:RefreshDataNextFrame()
  self:UpdateButtonType()
end

function c_UMG_WP_HilbertGemCard:GetShowGemLevel()
  if self.GemDataConfig and self.GemCardData then
    if self.GemCardData.UpToLevel then
      return self.GemCardData.UpToLevel
    elseif self.GemCardData.GemLevel then
      return self.GemCardData.GemLevel
    elseif self.GemDataConfig.GemLevel then
      return self.GemDataConfig.GemLevel
    end
  end
  return 1
end

function c_UMG_WP_HilbertGemCard:PlaySlotAnimation(InSlotLevel, ParentController, CallBack, ...)
  if not InSlotLevel or not ParentController then
    return
  end
  self.SlotLevel = InSlotLevel
  self.bSwitchToSlotContent = true
  if self.WidgetBP.Overlay_Bonous then
    self.WidgetBP.Overlay_Bonous:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local SlotInfo = {
    ParentController = ParentController,
    CallBack = CallBack,
    CallBackParams = table.pack(...)
  }
  self.SlotInfo = SlotInfo
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Bonous_In",
    LuaObject = ParentController,
    Callback = CallBack,
    CallbackParams = table.pack(...),
    AnimationParams = {StartAtTime = 0}
  }
  local bPlayed, TimerHandleId = ParentController:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  SlotInfo.TimerHandleId = bPlayed and TimerHandleId or nil
end

function c_UMG_WP_HilbertGemCard:TryStopSlotAnimation()
  if UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Bonous_In") then
    if self.SlotInfo and self.SlotInfo.ParentController and self.WidgetBP.Bonous_In then
      local ParentController = self.SlotInfo.ParentController
      local TimerHandleId = self.SlotInfo.TimerHandleId
      self.SlotInfo.TimerHandleId = nil
      if not ParentController:CompleteTimerAnimation(TimerHandleId) then
        ParentController:StopUserWidgetAnimation(self.WidgetBP, "Bonous_In")
      end
    end
    self:SwitchToSlotContent()
    return true
  end
  return false
end

function c_UMG_WP_HilbertGemCard:SwitchToSlotContent()
  if not self.bSwitchToSlotContent then
    return
  end
  self.bSwitchToSlotContent = false
  local SlotData = self:GetGemDataConfigByIDAndLevel(self.GemDataConfig.GemID, self.SlotLevel)
  if not SlotData then
    return
  end
  if self.WidgetBP.Text_Name then
    self.WidgetBP.Text_Name:SetText(self:GetTextUseID(SlotData.Name))
  end
  if self.WidgetBP.Text_Cost then
    self.WidgetBP.Text_Cost:SetText(self:GetTextUseID(1910000208, self.GemDataConfig.Cost))
    self:SetWidgetLuaBindingValue("Overlay_Cost_Visibility", 0 == tonumber(self.GemDataConfig.Cost) and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.RichText_Content then
    self.WidgetBP.RichText_Content:SetText(self:GetDesc(self.GemCardData.GemID, self.SlotLevel))
  end
  self:SetLevelText(0, self.SlotLevel)
end

function c_UMG_WP_HilbertGemCard:OnBtnClicked()
  self.Delegate_ButtonClickEvent:ExecuteIfBind()
end

function c_UMG_WP_HilbertGemCard:OnCardClicked()
  self.Delegate_CardClickEvent:ExecuteIfBind()
end

function c_UMG_WP_HilbertGemCard:GetGemDataConfigByIDAndLevel(InGamID, InLevel)
  local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, InGamID)
  if not GemDataConfig then
    _SP.Logger.LogWarn("t_CSM_PUI_WP_GemCard:GetGemDataConfigByIDAndLevel - Could not find GemID %s in P_WPGem", tostring(InGamID))
    return
  end
  local LabelList = {}
  if GemDataConfig.GemTag then
    for index, TagID in pairs(GemDataConfig.GemTag) do
      if index <= MaxTagNum then
        local GemTagConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPGemTag, TagID)
        if GemTagConfig then
          table.insert(LabelList, GemTagConfig.GemTypeName or 0)
        end
      end
    end
  end
  local Cost = 0
  if GemDataConfig.Cost then
    for index, value in ipairs(GemDataConfig.Cost) do
      Cost = value
      if index == InLevel then
        break
      end
    end
  end
  local OutData = {
    GemID = InGamID,
    Name = GemDataConfig.GemName or "",
    GemIcon = GemDataConfig.GemIcon or "",
    Cost = Cost,
    LabelList = LabelList,
    MaxLevel = GemDataConfig.GemLevelMax or 1,
    GemModeType = GemDataConfig.ModeType or EGemModeType.Normal
  }
  return OutData
end

function c_UMG_WP_HilbertGemCard:GetDesc(GemID, Level)
  if nil == GemID or nil == Level then
    return ""
  end
  local bBriefDescEnable = false
  if self:GetEnableBriefDesc() and self.SM_WantedPosterGameplay then
    bBriefDescEnable = self.SM_WantedPosterGameplay:IsGemDescBriefEnable()
  end
  local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if nil == GemDataConfig then
    _SP.Logger.LogCfgError("P_WPGem", GemID, nil, "c_UMG_WP_HilbertActivatorChoosePanel:GemActivatorMiniDisplay: Gem data not found for id = %s", tostring(GemID))
    return
  end
  local DescPrefixID = GemDataConfig.AllGemEffectPrefix
  if self.GemDataSys then
    local HeroIndex = self.GemDataSys:GetGemInBag(GemID)
    if HeroIndex and 1 == HeroIndex then
      DescPrefixID = GemDataConfig.MainGemEffectPrefix
    end
  end
  local DescSource = bBriefDescEnable and GemDataConfig.BriefDesc or GemDataConfig.GemEffectDesc
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(DescSource))
  local ParamList = self.GemDataSys:GetGemLevelParamByLevel(GemID, Level)
  if ParamList then
    for index, value in pairs(ParamList) do
      local valueText = self:FormatValue(value.paramValue, value.format)
      valueText = string.gsub(valueText, "%%", "%%%%")
      Text = string.gsub(Text, "{" .. index - 1 .. "}", valueText)
    end
  end
  if DescPrefixID then
    Text = self:GetTextUseID(DescPrefixID) .. Text
  end
  local PopupLinkText = _SP.UIUtil.FormatAnnotation_PopupLink(Text)
  return _SP.RichTextUtil.TryRichTextConversation(PopupLinkText)
end

function c_UMG_WP_HilbertGemCard:OnClickedHyperLink(DelegateID, HyperLinkContent)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false)
  end
end

function c_UMG_WP_HilbertGemCard:PromoteClickedHyperLinkData()
  local RichText = self.WidgetBP.RichText_Content
  if not RichText or not RichText.HyperlinkDatas then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard:PromoteClickedHyperLinkData RichText_Content or HyperlinkDatas is nil")
    return
  end
  local HyperlinkDatas = RichText.HyperlinkDatas
  local Num = HyperlinkDatas:Length()
  local ClickedIndex
  for Index = 1, Num do
    local LinkWidget = HyperlinkDatas:Get(Index).HyperLinkWidget
    if LinkWidget and LinkWidget:IsHovered() then
      ClickedIndex = Index
      break
    end
  end
  if not ClickedIndex then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard:PromoteClickedHyperLinkData no hovered hyperlink found")
    return
  end
  local ClickedData = HyperlinkDatas:Get(ClickedIndex)
  for Index = 1, ClickedIndex - 1 do
    local Data = HyperlinkDatas:Get(Index)
    if Data.Content == ClickedData.Content and Data.PopupText ~= "" then
      HyperlinkDatas:Set(Index, ClickedData)
      HyperlinkDatas:Set(ClickedIndex, Data)
      return
    end
  end
end

function c_UMG_WP_HilbertGemCard:OnLoadedIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function c_UMG_WP_HilbertGemCard:OnLoadedBg(Texture)
  if not Texture then
    return
  end
  self.WidgetBP:SetBgImage(Texture)
end

function c_UMG_WP_HilbertGemCard:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_WP_HilbertGemCard:FormatValue(value, type)
  if nil == value then
    return ""
  end
  local v = math.abs(value)
  if 3 == type then
    v = v * 100
  elseif 4 == type then
    v = v / 100
  end
  v = math.floor(v * 100 + 0.5) / 100
  local str = string.format("%.2f", v)
  str = str:gsub("%.?0+$", "")
  if 2 == type or 3 == type or 4 == type then
    return str .. "%"
  end
  return str
end

function c_UMG_WP_HilbertGemCard:ResetView()
  if self.WidgetBP.Overlay_Bonous then
    self.WidgetBP.Overlay_Bonous:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Btn_ClickArea then
    self.WidgetBP.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.Reset then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Reset)
  end
end

function c_UMG_WP_HilbertGemCard:InitDetailTipList()
  self.AnnotationIDList = {}
  if self.WidgetBP.RichText_Content and self.WidgetBP.RichText_Content.HyperlinkDatas then
    local HyperlinkDatas = self.WidgetBP.RichText_Content.HyperlinkDatas:ToTable()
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

function c_UMG_WP_HilbertGemCard:CanShowDetailTip()
  return self.AnnotationIDList and #self.AnnotationIDList > 0
end

function c_UMG_WP_HilbertGemCard:OnDetailClicked()
  if self:CanShowDetailTip() then
    local Params = {}
    for _, AnnotationID in pairs(self.AnnotationIDList) do
      Params[#Params + 1] = {ID = AnnotationID}
    end
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false)
  end
end

function c_UMG_WP_HilbertGemCard:RefreshDataNextFrame()
  self:RegisterCoreTick()
  self.bRefreshDataNextFrame = true
end

function c_UMG_WP_HilbertGemCard:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_WP_HilbertGemCard:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WP_HilbertGemCard:OnCoreTick(DeltaTime)
  if self.bRefreshDataNextFrame then
    self.bRefreshDataNextFrame = false
    self:RefreshData()
    self:UnRegisterCoreTick()
  end
end

function c_UMG_WP_HilbertGemCard:RefreshData()
  self:InitDetailTipList()
  self:CheckDetailPromptOverlayShow()
  self:AutoSwtichNavigationContextID()
end

function c_UMG_WP_HilbertGemCard:SetCardSlot(CardSlotInfo)
  if self.QuickNumPressHandleID ~= nil and self.CardSlotInfo and self.CardSlotInfo.Delegate then
    self.CardSlotInfo.Delegate:UnRegister(self.QuickNumPressHandleID)
    self.QuickNumPressHandleID = nil
  end
  self.CardSlotInfo = CardSlotInfo
  if CardSlotInfo then
    local KeyStr = "<img id=\"%s\"/>"
    local NumStrs = {
      [1] = "One",
      [2] = "Two",
      [3] = "Three"
    }
    local CardIndex = CardSlotInfo.SlotIndex
    self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_InputPrompt:WBPSetText(string.format(KeyStr, NumStrs[CardIndex]))
    if CardSlotInfo.Delegate then
      self.QuickNumPressHandleID = CardSlotInfo.Delegate:Register(self, self.OnKeyboardNumClicked)
    else
      _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:SetCardSlot CardSlotInfo.Delegate is nil pls check")
    end
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_WP_HilbertGemCard:InitFlipCardGemLinkInfo(GemBriefData, GemChainViewData)
  if not GemBriefData then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:InitFlipCardGemLinkInfo GemBriefData is nil pls check")
    return
  end
  if not GemChainViewData then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:InitFlipCardGemLinkInfo GemChainViewData is nil pls check")
    return
  end
  self.bRandomRewardShow = true
  self.GemBriefData = GemBriefData
  self.GemChainViewData = GemChainViewData
  local GemLinkList = GemChainViewData.OrderedEdges
  self.GemLinkList = GemLinkList
  self:ControlFlipBtnShow(false)
  self:ReturnMainCard()
  local MainGemLinkData = GemBriefData.MainEdge
  self:ControlMainLinkShow(nil ~= MainGemLinkData)
  self:SetWidgetLuaBindingValue("Overlay_Decoration_Visibility", nil == MainGemLinkData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if MainGemLinkData then
    self.WidgetBP.HorizontalBox_Add:SetVisibility(MainGemLinkData.EdgeType == "Evolve" and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    local SourceGemItem
    if MainGemLinkData.EdgeType == "Merge" then
      SourceGemItem = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem01)
      self:SetWidgetLuaBindingValue("WidgetSwitcher_GemBg_ActiveWidgetIndex", 0)
    else
      SourceGemItem = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem02)
      self:SetWidgetLuaBindingValue("WidgetSwitcher_GemBg_ActiveWidgetIndex", 1)
    end
    SourceGemItem:SetGemData(MainGemLinkData.SourceNodes[1])
    SourceGemItem:ControlGemBtnVisible()
    local TargetGemItem = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem03)
    TargetGemItem:SetGemData(MainGemLinkData.TargetNode)
    TargetGemItem:ControlGemBtnVisible()
    self.WidgetBP.Text_Num:SetVisibility(GemBriefData.AdditionalUnlockedCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Text_Num:SetText("+" .. tostring(GemBriefData.AdditionalUnlockedCount))
  end
  local GemItem = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem)
  GemItem:SetGemIcon(GemBriefData.CurrentGemID)
  GemItem:ControlGemBtnVisible()
  self:UpdateGemList(GemChainViewData)
  self.WidgetBP.GemLink_Tips:SetVisibility(GemBriefData.UndiscoveredCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if GemBriefData.UndiscoveredCount then
    self.WidgetBP.GemLink_Tips.Text_Tips:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1910000319, nil, "x" .. tostring(GemBriefData.UndiscoveredCount)))
  end
  if not self.bGemCardLinkInited then
    self.bGemCardLinkInited = true
    if self.WidgetBP.Btn_Flip then
      self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Flip.Btn_ClickArea.OnClicked, self, self.OnFlipCardClicked)
    end
    local GemDataModule = self:GetGemDataModule()
    if not GemDataModule then
      _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:InitFlipCardGemLinkInfo GemDataModule is nil pls check")
      return
    end
    self.GemDataChangedHandleID = GemDataModule:RegisterGemChainChangedEvent(self, self.OnGemDataChaned)
    self.WidgetBP.Text_Link:SetText(self:GetTextUseID(1910000315))
  end
end

function c_UMG_WP_HilbertGemCard:OnGemDataChaned(Payload)
  if Payload.LoadState ~= "Ready" then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:OnGemDataChaned Payload.LoadState is not Ready pls check" .. tostring(Payload.ErrorCode))
    return
  end
  local AffectedGemIDs = Payload.AffectedGemIDs
  for _, GemID in pairs(AffectedGemIDs) do
    if GemID == self.GemBriefData.CurrentGemID then
      self:UpdateGemList()
      self:ReturnMainCard()
      return
    end
  end
end

function c_UMG_WP_HilbertGemCard:UpdateGemList(GemChainViewData)
  if not GemChainViewData then
    local GemDataModule = self:GetGemDataModule()
    if not GemDataModule then
      _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:UpdateGemList GemDataModule is nil pls check")
      return
    end
    local GemID = self.GemBriefData.CurrentGemID
    GemChainViewData = GemDataModule:GetGemChainViewData(GemID)
  end
  local GemLinkList = GemChainViewData.OrderedEdges
  self.GemLinkList = GemLinkList
  if GemLinkList then
    self.WidgetBP.UniFallView_List:BP_SetListItems(#GemLinkList)
  end
end

function c_UMG_WP_HilbertGemCard:OnKeyboardNumClicked(NumIndex)
  if not self.CardSlotInfo then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:OnKeyboardNumClicked CardSlotInfo is nil pls check")
    return
  end
  if NumIndex == self.CardSlotInfo.SlotIndex then
    self:OnCardClicked()
  end
end

function c_UMG_WP_HilbertGemCard:GetGemDataModule()
  return self:GetOtherSubModule("WantedPosterGemSystem")
end

function c_UMG_WP_HilbertGemCard:ReturnMainCard(bNotStopOtherAnim)
  self:_FlipCard(true, bNotStopOtherAnim)
end

function c_UMG_WP_HilbertGemCard:OnFlipCardClicked()
  self:_FlipCard(not self.bShowMainCard)
end

function c_UMG_WP_HilbertGemCard:GetCanFlipCard()
  for AnimName, _ in pairs(self.PlayAnims) do
    if BanFlipAnims[AnimName] then
      return false
    end
  end
  return true
end

function c_UMG_WP_HilbertGemCard:_FlipCard(bShowMainCard, bNotStopOtherAnim)
  if not self:GetCanFlipCard() then
    return
  end
  if nil ~= bShowMainCard and self.bShowMainCard == bShowMainCard then
    return
  end
  self.bShowMainCard = true == bShowMainCard
  self:_OnFlipStartCheck()
  self:PlayAnimation(self.bShowMainCard and "Flip_Out" or "Flip_In", bNotStopOtherAnim, self, self._OnFlipEndCheck)
  self:SetWidgetLuaBindingValue("Overlay_Input_FocusList_Visibility", self.bShowMainCard and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:CheckDetailPromptOverlayShow()
end

function c_UMG_WP_HilbertGemCard:_OnFlipStartCheck()
  self:SetWidgetLuaBindingValue("RichText_Content_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UniFallView_List_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_HilbertGemCard:_OnFlipEndCheck()
  self:SetWidgetLuaBindingValue("RichText_Content_Visibility", self.bShowMainCard and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UniFallView_List_Visibility", self.bShowMainCard and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_HilbertGemCard:SetCardTitle(LocalizeID)
  if LocalizeID then
    self.WidgetBP.Overlay_Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Current:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(LocalizeID))
  end
end

function c_UMG_WP_HilbertGemCard:GetEnableBriefDesc()
  return self.bEnableBriefDesc
end

function c_UMG_WP_HilbertGemCard:SetEnableBriefDesc(bEnableBriefDesc)
  self.bEnableBriefDesc = bEnableBriefDesc
  if bEnableBriefDesc then
    if not self.DescBriefHandle then
      self.DescBriefHandle = self.SM_WantedPosterGameplay:RegisterDescBriefChange(self, self.OnBriefDescibeChanged)
    end
  elseif self.SM_WantedPosterGameplay and self.DescBriefHandle then
    self.SM_WantedPosterGameplay:UnRegisterDescBriefChange(self.DescBriefHandle)
    self.DescBriefHandle = nil
  end
end

function c_UMG_WP_HilbertGemCard:OnBriefDescibeChanged()
  if self.WidgetBP.RichText_Content and self.GemCardData then
    self.WidgetBP.RichText_Content:SetText(self:GetDesc(self.GemCardData.GemID, self:GetShowGemLevel()))
  end
end

function c_UMG_WP_HilbertGemCard:OnGemItemClicked(GemItemObj)
  local SM_WantedPosterSettlement = self:GetOtherSubModule("WantedPosterSettlement")
  if not SM_WantedPosterSettlement then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:OnGemItemClicked SM_WantedPosterSettlement is nil pls check")
    return
  end
  local SettlementSys = SM_WantedPosterSettlement:GetSubModuleSystem("WantedPosterSettlement")
  if not SettlementSys then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:OnGemItemClicked SettlementSys is nil pls check")
    return
  end
  local GemData = GemItemObj:GetGemData()
  if not GemData then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:OnGemItemClicked GemData is nil pls check")
    return
  end
  local GemLevel = GemItemObj:GetMaxGemLevel()
  SettlementSys:ShowGemDescTips(GemItemObj.WidgetBP, GemData.GemID, GemLevel)
end

function c_UMG_WP_HilbertGemCard:_InitGemCombination(Index, Widget, EntryWidgetControllerID)
  local ItemIndex = Index + 1
  local CombinationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  local GemLinkData = self.GemLinkList[ItemIndex]
  if not GemLinkData then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:_InitGemCombination GemLinkData is nil pls check")
  end
  CombinationController:SetGemByCombinationData(GemLinkData)
  CombinationController:RegisterClickHandle(self, self.OnGemItemClicked)
end

function c_UMG_WP_HilbertGemCard:BindEvent_UniFallView_List_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self:_InitGemCombination(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_WP_HilbertGemCard:CanShowFlipBtn()
  if self.GemChainViewData and self.GemChainViewData.OrderedEdges then
    return #self.GemChainViewData.OrderedEdges > 0 or self.GemChainViewData.UndiscoveredCount > 0
  end
end

function c_UMG_WP_HilbertGemCard:ControlFlipBtnShow(bShow)
  self:SetWidgetLuaBindingValue("Overlay_Flip_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertGemCard:ControlMainLinkShow(bShow)
  self:SetWidgetLuaBindingValue("SizeBox_Gem_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertGemCard:ResetFlipCardShow()
  self:ControlNumPromptVisi(false)
  self:ControlFlipBtnShow(false)
  self:ReturnMainCard()
end

function c_UMG_WP_HilbertGemCard:ControlNumPromptVisi(bShow)
  self.WidgetBP.UMG_InputPrompt:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertGemCard:OnInputDeviceChanged(InputDeviceType)
  if 1 == InputDeviceType then
    self:ControlNumPromptVisi(true)
  else
    self:ControlNumPromptVisi(false)
  end
end

function c_UMG_WP_HilbertGemCard:SetDisableDetailPromptOverlayShowAndCheck(bDisableDetailShowAndbCheck)
  self.bDisableDetailShowAndbCheck = bDisableDetailShowAndbCheck
  if bDisableDetailShowAndbCheck then
    self:ControlDetailPromptOverlayShow(false)
  end
end

function c_UMG_WP_HilbertGemCard:CheckDetailPromptOverlayShow()
  if self.bDisableDetailShowAndbCheck then
    return
  end
  if self.bShowMainCard and self:CanShowDetailTip() then
    if self.CardSlotInfo then
      self:ControlDetailPromptOverlayShow(self.bIsSelected)
      return
    end
    self:ControlDetailPromptOverlayShow(true)
  else
    self:ControlDetailPromptOverlayShow(false)
  end
end

function c_UMG_WP_HilbertGemCard:AutoSwtichNavigationContextID()
  local NavigationContextID = 0
  if self.WidgetBP.Scroll_Text then
    if self.WidgetBP.Scroll_Text:GetScrollOffsetOfEnd() > 0 then
      if self:CanShowDetailTip() then
        NavigationContextID = 4
      else
        NavigationContextID = 2
      end
    elseif self:CanShowDetailTip() then
      NavigationContextID = 3
    end
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, NavigationContextID, false)
end

function c_UMG_WP_HilbertGemCard:ControlDetailPromptOverlayShow(bShowDetailOverLay)
  self:SetWidgetLuaBindingValue("Overlay_Input_Visibility", bShowDetailOverLay and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertGemCard:ControlGemLinkBtnShow(bShowGemlinkBtn, bShowLB)
  local GemDataModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if not GemDataModule then
    _SP.Logger.LogError("c_UMG_WP_HilbertGemCard:SetGemData GemDataModule is nil pls check")
    return
  end
  local GemChainViewData = GemDataModule:GetGemChainViewData(self.GemCardData.GemID)
  local bHasChainViewData = false
  if GemChainViewData and GemChainViewData.OrderedEdges and #GemChainViewData.OrderedEdges > 0 then
    bHasChainViewData = true
  end
  self:SetWidgetLuaBindingValue("Overlay_LinkBtn_Visibility", bShowGemlinkBtn and bHasChainViewData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if bShowLB then
    self:SetWidgetLuaBindingLocalizedText("Key_Link_WBPText", 1000001005)
  else
    self:SetWidgetLuaBindingLocalizedText("Key_Link_WBPText", 1000001006)
  end
end

function c_UMG_WP_HilbertGemCard:GetGemID()
  return self.GemCardData.GemID
end

function c_UMG_WP_HilbertGemCard:BindEvent_Btn_Link_ButtonClickedEvent()
  local GemID = self:GetGemID()
  _SP.SystemFunctionController:SwitchFloatingGroup("GemLinkUI", "GemLinkUI", {GemID = GemID}, false)
end

function c_UMG_WP_HilbertGemCard:BindEvent_Button_MainLink_OnClicked()
  if self.bIsSelected then
    self:OnFlipCardClicked()
  else
    self:OnCardClicked()
  end
end

function c_UMG_WP_HilbertGemCard:_AnimPlayStartCallback(AnimationName)
  if nil ~= StartCallAnims[AnimationName] then
    self:SetWidgetLuaBindingValue("Panel_Verso_Visibility", StartCallAnims[AnimationName] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if string.find(AnimationName, "Flip") then
    self:ResetFocus()
  end
end

function c_UMG_WP_HilbertGemCard:_AnimPlayFinishedCallback(AnimationName)
  if nil ~= EndCallAnims[AnimationName] then
    self:SetWidgetLuaBindingValue("Panel_Verso_Visibility", EndCallAnims[AnimationName] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if string.find(AnimationName, "Flip") then
    self:ResetFocus()
  end
end

function c_UMG_WP_HilbertGemCard:ResetFocus()
  if self.bIsSelected and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.UIManager:SwitchFocus(self.WidgetBP.CanvasPanel_1)
  end
end

function c_UMG_WP_HilbertGemCard:TryCloseAllTips()
  local tipsModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if nil ~= tipsModule then
    tipsModule:CloseFloatingWindow()
  end
end

return c_UMG_WP_HilbertGemCard
