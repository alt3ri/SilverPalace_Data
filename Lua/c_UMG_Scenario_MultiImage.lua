local c_UMG_Scenario_MultiImage = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_MultiImage:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnInitialize")
  self.IsMultiImagePaused = false
end

function c_UMG_Scenario_MultiImage:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnUnInitialize")
  self:UnRegisterSummaryPopupStateChangedEvent()
  self:UnRegisterReviewOpenStateChangedEvent()
  if self.SwitchTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.SwitchTimerHandle)
    self.SwitchTimerHandle = nil
  end
  self:StopMixTransition()
  self.CurrentPlayingAnimName = nil
  self.IsMultiImagePaused = false
  self:CancelIconLoad()
end

function c_UMG_Scenario_MultiImage:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnShow")
end

function c_UMG_Scenario_MultiImage:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnOpenScenarioWidget")
  self:RegisterSummaryPopupStateChangedEvent()
  self:RegisterReviewOpenStateChangedEvent()
  if self.WidgetBP and self.WidgetBP:IsValid() and OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 and OpenData.TexturePathList and OpenData.TexturePathList ~= "" then
    self.OpenData = OpenData
    self:ApplyMatchSizeLayout(OpenData.MatchSize)
    self.TexturePathArray = _SP.SPUtil.split(OpenData.TexturePathList, ",")
    if self.TexturePathArray and #self.TexturePathArray > 0 then
      if #self.TexturePathArray > 10 then
        _SP.Logger.LogError("c_UMG_Scenario_MultiImage:OnOpenScenarioWidget - image count exceeds UMG limit: " .. #self.TexturePathArray)
        self:UnRegisterSummaryPopupStateChangedEvent()
        self:UnRegisterReviewOpenStateChangedEvent()
        return
      end
      self.TextureNameArray = {}
      for i = 1, #self.TexturePathArray do
        local Name = string.match(self.TexturePathArray[i], "%.([^%.]+)$")
        Name = Name or string.match(self.TexturePathArray[i], "/([^/]+)$")
        self.TextureNameArray[i] = Name
      end
      self:CancelIconLoad()
      if self.SwitchTimerHandle then
        self.ViewModel:ClearTimer(self.SwitchTimerHandle)
        self.SwitchTimerHandle = nil
      end
      self:StopMixTransition()
      self.CurrentPlayingAnimName = nil
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:FlushAnimations()
      self:HideAllImages()
      self.WidgetBP.Image_BG_Black:SetRenderOpacity(0)
      self.WidgetBP.Image_BG_White:SetRenderOpacity(0)
      self.WidgetBP.Image_BG:SetColorAndOpacity(UE.FLinearColor(0, 0, 0, 1))
      self.WidgetBP.Image_BG:SetRenderOpacity(1)
      self.WidgetBP.Image_BG:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP:SetRenderOpacity(1)
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnOpenScenarioWidget - black background Visible before loading")
      self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
      self.IconLoadHandler = self.IconLoader:LoadIconList(self.TexturePathArray, self, self.OnLoadIconFinish)
    end
  end
end

function c_UMG_Scenario_MultiImage:CancelIconLoad()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.IconLoadHandler = nil
end

function c_UMG_Scenario_MultiImage:ApplyMatchSizeLayout(MatchSize)
  self.bMatchSize = true == MatchSize or 1 == MatchSize or "1" == MatchSize or type(MatchSize) == "string" and string.lower(MatchSize) == "true"
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:ApplyMatchSizeLayout - WidgetBP is invalid, return")
    return
  end
  if not self.bMatchSize then
    return
  end
  for Index = 1, 10 do
    local ImageWidget = self.WidgetBP["Image_Multi_" .. Index]
    if ImageWidget then
      local OverlaySlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(ImageWidget)
      if OverlaySlot then
        OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Center)
        OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
      else
        _SP.Logger.Log("c_UMG_Scenario_MultiImage:ApplyMatchSizeLayout - OverlaySlot is invalid, index=" .. Index)
      end
    end
  end
end

function c_UMG_Scenario_MultiImage:RefreshBackgroundVisibility()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:RefreshBackgroundVisibility - WidgetBP is invalid, return")
    return
  end
  local ImageBG = self.WidgetBP.Image_BG
  if not ImageBG then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:RefreshBackgroundVisibility - Image_BG is invalid, return")
    return
  end
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  if not ViewportSize or ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:RefreshBackgroundVisibility - ViewportSize is invalid, hide Image_BG")
    ImageBG:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local CurrentSizeScale = ViewportSize.X / ViewportSize.Y
  local bIsWiderThanTwentyOneByNine = ViewportSize.X / ViewportSize.Y > 2.3333333333333335
  local Visibility = bIsWiderThanTwentyOneByNine and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ImageBG:SetVisibility(Visibility)
end

function c_UMG_Scenario_MultiImage:OnLoadIconFinish(TextureList, IconPaths)
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnLoadIconFinish")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.TexturePathArray and #self.TexturePathArray > 0 then
    if self.IconLoadHandler then
      self.IconLoader:ReleaseHandle(self.IconLoadHandler)
      self.IconLoadHandler = nil
    end
    local TextureMap = {}
    for i = 1, #TextureList do
      local TextureName = TextureList[i]:GetName()
      TextureMap[TextureName] = TextureList[i]
    end
    for i = 1, #self.TextureNameArray do
      local ImgWidget = self.WidgetBP["Image_Multi_" .. i]
      local Texture = TextureMap[self.TextureNameArray[i]]
      if ImgWidget and Texture then
        ImgWidget:SetBrushFromTexture(Texture, true)
        ImgWidget:SetRenderOpacity(1)
        ImgWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self:InitImageSwitchState()
  end
end

function c_UMG_Scenario_MultiImage:HideAllImages()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:HideAllImages")
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:HideAllImages - WidgetBP is invalid, return")
    return
  end
  local ImageCount = self.ImageTotalCount or 0
  if ImageCount <= 0 and self.TexturePathArray then
    ImageCount = #self.TexturePathArray
  end
  if ImageCount <= 0 and self.TextureNameArray then
    ImageCount = #self.TextureNameArray
  end
  if ImageCount > 0 then
    for Index = 1, ImageCount do
      local ImgWidget = self.WidgetBP["Image_Multi_" .. Index]
      if ImgWidget then
        ImgWidget:SetRenderOpacity(1)
        ImgWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  local Index = ImageCount + 1
  while self.WidgetBP["Image_Multi_" .. Index] do
    self.WidgetBP["Image_Multi_" .. Index]:SetRenderOpacity(1)
    self.WidgetBP["Image_Multi_" .. Index]:SetVisibility(UE.ESlateVisibility.Collapsed)
    Index = Index + 1
  end
end

function c_UMG_Scenario_MultiImage:RegisterSummaryPopupStateChangedEvent()
  if self.Handle_OnSummaryPopupStateChangedEvent or not self.ParentSubModule.SubSystems.ScenarioUISys then
    return
  end
  self.Handle_OnSummaryPopupStateChangedEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnSummaryPopupStateChangedEvent(self, self.OnSummaryPopupStateChanged)
  self:RefreshMultiImagePauseState()
end

function c_UMG_Scenario_MultiImage:UnRegisterSummaryPopupStateChangedEvent()
  if self.Handle_OnSummaryPopupStateChangedEvent and self.ParentSubModule.SubSystems.ScenarioUISys then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSummaryPopupStateChangedEvent(self.Handle_OnSummaryPopupStateChangedEvent)
    self.Handle_OnSummaryPopupStateChangedEvent = nil
  end
end

function c_UMG_Scenario_MultiImage:OnSummaryPopupStateChanged()
  self:RefreshMultiImagePauseState()
end

function c_UMG_Scenario_MultiImage:RegisterReviewOpenStateChangedEvent()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if self.Handle_OnReviewOpenStateChangedEvent or not ScenarioUISys then
    return
  end
  self.Handle_OnReviewOpenStateChangedEvent = ScenarioUISys:RegisterOnReviewOpenStateChangedEvent(self, self.OnReviewOpenStateChanged)
  self:RefreshMultiImagePauseState()
end

function c_UMG_Scenario_MultiImage:UnRegisterReviewOpenStateChangedEvent()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if self.Handle_OnReviewOpenStateChangedEvent and ScenarioUISys then
    ScenarioUISys:UnRegisterOnReviewOpenStateChangedEvent(self.Handle_OnReviewOpenStateChangedEvent)
    self.Handle_OnReviewOpenStateChangedEvent = nil
  end
end

function c_UMG_Scenario_MultiImage:OnReviewOpenStateChanged()
  self:RefreshMultiImagePauseState()
end

function c_UMG_Scenario_MultiImage:RefreshMultiImagePauseState()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys then
    return
  end
  if ScenarioUISys.bIsReviewOpened == true then
    self:PauseMultiImageSwitch()
  elseif ScenarioUISys:IsSummaryPopupOpened() then
    self:PauseMultiImageSwitch()
  else
    self:ResumeMultiImageSwitch()
  end
end

function c_UMG_Scenario_MultiImage:PauseMultiImageSwitch()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:PauseMultiImageSwitch")
  self.IsMultiImagePaused = true
  if self.SwitchTimerHandle and self.ViewModel then
    self.ViewModel:PauseTimerByHandleID(self.SwitchTimerHandle)
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.CurrentPlayingAnimName then
    local CurrentAnim = self.WidgetBP[self.CurrentPlayingAnimName]
    if CurrentAnim then
      self.WidgetBP:SetPlaybackSpeed(CurrentAnim, 0)
    end
  end
end

function c_UMG_Scenario_MultiImage:ResumeMultiImageSwitch()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:ResumeMultiImageSwitch")
  if self.IsMultiImagePaused ~= true then
    return
  end
  self.IsMultiImagePaused = false
  if self.SwitchTimerHandle and self.ViewModel then
    self.ViewModel:ContinueTimerByHandleID(self.SwitchTimerHandle)
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.CurrentPlayingAnimName then
    local CurrentAnim = self.WidgetBP[self.CurrentPlayingAnimName]
    if CurrentAnim then
      self.WidgetBP:SetPlaybackSpeed(CurrentAnim, 1)
    end
  end
end

function c_UMG_Scenario_MultiImage:InitImageSwitchState()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:InitImageSwitchState")
  if not (self.OpenData and self.TexturePathArray) or #self.TexturePathArray <= 0 then
    return
  end
  self.ImageStayTimeArray = {}
  if self.OpenData.ImageStayTimeList and self.OpenData.ImageStayTimeList ~= "" then
    self.ImageStayTimeArray = _SP.SPUtil.split(self.OpenData.ImageStayTimeList, ",")
  end
  self.CurrentImageIndex = 1
  self.ImageTotalCount = #self.TexturePathArray
  self:ParseSwitchConfig()
  self:StartSwitchSequence(self.StartType, self.StartRate, "opening")
end

function c_UMG_Scenario_MultiImage:NormalizeSwitchType(SwitchType)
  if "Black" == SwitchType or "black" == SwitchType then
    return "Black"
  end
  if "Mix" == SwitchType or "mix" == SwitchType then
    return "Mix"
  end
  if nil == SwitchType or "" == SwitchType or "White" == SwitchType or "white" == SwitchType then
    return "White"
  end
  _SP.Logger.LogError("c_UMG_Scenario_MultiImage:NormalizeSwitchType - invalid value: " .. tostring(SwitchType))
  return "White"
end

function c_UMG_Scenario_MultiImage:NormalizeSwitchRate(Rate)
  local NormalizedRate = tonumber(Rate)
  if 1 == NormalizedRate or 2 == NormalizedRate or 3 == NormalizedRate then
    return NormalizedRate
  end
  if nil ~= Rate and "" ~= Rate then
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:NormalizeSwitchRate - invalid value: " .. tostring(Rate))
  end
  return 1
end

function c_UMG_Scenario_MultiImage:ParseSwitchConfig()
  self.StartType = self:NormalizeSwitchType(self.OpenData.StartType)
  self.StartRate = self:NormalizeSwitchRate(self.OpenData.StartRate)
  self.EndType = self:NormalizeSwitchType(self.OpenData.EndType)
  self.EndRate = self:NormalizeSwitchRate(self.OpenData.EndRate)
  local RawTypeArray = {}
  if self.OpenData.SwitchTypeList and self.OpenData.SwitchTypeList ~= "" then
    RawTypeArray = _SP.SPUtil.split(self.OpenData.SwitchTypeList, ",")
  end
  local RawRateArray = {}
  if self.OpenData.SwitchRateList and "" ~= self.OpenData.SwitchRateList then
    RawRateArray = _SP.SPUtil.split(self.OpenData.SwitchRateList, ",")
  end
  local TransitionCount = math.max(0, self.ImageTotalCount - 1)
  self.SwitchTypeArray = {}
  self.SwitchRateArray = {}
  for Index = 1, TransitionCount do
    self.SwitchTypeArray[Index] = self:NormalizeSwitchType(RawTypeArray[Index])
    self.SwitchRateArray[Index] = self:NormalizeSwitchRate(RawRateArray[Index])
  end
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:ParseSwitchConfig - transitionCount=" .. TransitionCount)
end

function c_UMG_Scenario_MultiImage:StartSwitchSequence(SwitchType, Rate, SequenceType)
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:StartSwitchSequence - switchType=" .. SwitchType .. " rate=" .. Rate .. " sequenceType=" .. SequenceType)
  self.CurrentSwitchType = SwitchType
  self.CurrentSwitchRate = Rate
  self.CurrentSequenceType = SequenceType
  if "Mix" == SwitchType then
    self:StartMixTransition(Rate, SequenceType)
  else
    self:StartAnimSequence(SwitchType, Rate, SequenceType)
  end
end

function c_UMG_Scenario_MultiImage:GetScreenAnimationName(AnimationPrefix, SwitchType, Rate)
  local AnimationName = AnimationPrefix .. "_0" .. Rate
  if "Black" == SwitchType then
    AnimationName = AnimationName .. "_Black"
  end
  return AnimationName
end

function c_UMG_Scenario_MultiImage:StartAnimSequence(SwitchType, Rate, SequenceType)
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:StartAnimSequence - switchType=" .. SwitchType .. " rate=" .. Rate .. " type=" .. SequenceType)
  local AnimInName = self:GetScreenAnimationName("Common_In", SwitchType, Rate)
  local AnimIn = self.WidgetBP[AnimInName]
  if AnimIn then
    self.CurrentPlayingAnimName = AnimInName
    self.WidgetBP:PlayAnimation(AnimIn)
    local Duration = AnimIn:GetEndTime()
    self.SwitchTimerHandle = self.ViewModel:StartTimer_Callback(Duration, self, self.OnSequenceCommonInFinish, {})
    if self.IsMultiImagePaused == true then
      self:PauseMultiImageSwitch()
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:StartAnimSequence - animation not found: " .. AnimInName)
    self.CurrentPlayingAnimName = nil
    self.SwitchTimerHandle = nil
    self:OnSequenceCommonInFinish()
  end
end

function c_UMG_Scenario_MultiImage:OnSequenceCommonInFinish()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnSequenceCommonInFinish - type=" .. (self.CurrentSequenceType or "nil"))
  self.SwitchTimerHandle = nil
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Error("c_UMG_Scenario_MultiImage:OnSequenceCommonInFinish - WidgetBP is invalid")
    return
  end
  if self.CurrentSequenceType == "opening" then
    local FirstWidget = self.WidgetBP.Image_Multi_1
    if FirstWidget then
      FirstWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP:RequestPaintInvalidation_PrePass()
    end
  end
  if self.CurrentSequenceType == "closing" then
    self:HideAllImages()
  end
  if self.CurrentSequenceType == "transition" then
    local CurrentWidget = self.WidgetBP["Image_Multi_" .. self.CurrentImageIndex]
    if CurrentWidget then
      CurrentWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.CurrentImageIndex = self.CurrentImageIndex + 1
    local NextWidget = self.WidgetBP["Image_Multi_" .. self.CurrentImageIndex]
    if NextWidget then
      NextWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP:RequestPaintInvalidation_PrePass()
    end
  end
  local AnimOutName = self:GetScreenAnimationName("Common_Out", self.CurrentSwitchType, self.CurrentSwitchRate)
  local AnimOut = self.WidgetBP[AnimOutName]
  if AnimOut then
    self.CurrentPlayingAnimName = AnimOutName
    self.WidgetBP:PlayAnimation(AnimOut)
    local Duration = AnimOut:GetEndTime()
    self.SwitchTimerHandle = self.ViewModel:StartTimer_Callback(Duration, self, self.OnSequenceCommonOutFinish, {})
    if self.IsMultiImagePaused == true then
      self:PauseMultiImageSwitch()
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:OnSequenceCommonInFinish - animation not found: " .. AnimOutName)
    self.CurrentPlayingAnimName = nil
    self.SwitchTimerHandle = nil
    self:OnSequenceCommonOutFinish()
  end
end

function c_UMG_Scenario_MultiImage:OnSequenceCommonOutFinish()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnSequenceCommonOutFinish - type=" .. (self.CurrentSequenceType or "nil"))
  self.SwitchTimerHandle = nil
  self.CurrentPlayingAnimName = nil
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Error("c_UMG_Scenario_MultiImage:OnSequenceCommonOutFinish - WidgetBP is invalid")
    return
  end
  if self.CurrentSequenceType == "closing" then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnSequenceCommonOutFinish - closing complete, set Collapsed")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self:StartNextImageTimer()
  end
end

function c_UMG_Scenario_MultiImage:GetMixDuration(Rate)
  local FrameCountByRate = {
    12,
    18,
    25
  }
  return FrameCountByRate[Rate] / 30
end

function c_UMG_Scenario_MultiImage:StartMixTransition(Rate, SequenceType)
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:StartMixTransition - rate=" .. Rate .. " type=" .. SequenceType)
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:StartMixTransition - WidgetBP is invalid")
    return
  end
  self:StopMixTransition()
  self.MixElapsedTime = 0
  self.MixDuration = self:GetMixDuration(Rate)
  self.MixPreviousWidget = nil
  self.MixNextWidget = nil
  if "opening" == SequenceType then
    self.MixNextWidget = self.WidgetBP.Image_Multi_1
  elseif "transition" == SequenceType then
    self.MixPreviousWidget = self.WidgetBP["Image_Multi_" .. self.CurrentImageIndex]
    self.MixNextWidget = self.WidgetBP["Image_Multi_" .. self.CurrentImageIndex + 1]
  elseif "closing" == SequenceType then
    self.MixPreviousWidget = self.WidgetBP["Image_Multi_" .. self.CurrentImageIndex]
  end
  if "closing" ~= SequenceType and not self.MixNextWidget then
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:StartMixTransition - next image widget is invalid")
    return
  end
  if "opening" ~= SequenceType and not self.MixPreviousWidget then
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:StartMixTransition - previous image widget is invalid")
    return
  end
  if self.MixPreviousWidget then
    self.MixPreviousWidget:SetRenderOpacity(1)
  end
  if self.MixNextWidget then
    if "transition" == SequenceType then
      self.MixNextWidget:SetRenderOpacity(1)
    else
      self.MixNextWidget:SetRenderOpacity(0)
    end
    self.MixNextWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:RequestPaintInvalidation_PrePass()
  end
  self.MixCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnMixCoreTick)
end

function c_UMG_Scenario_MultiImage:OnMixCoreTick(DeltaTime)
  if self.IsMultiImagePaused == true then
    return
  end
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.LogError("c_UMG_Scenario_MultiImage:OnMixCoreTick - WidgetBP is invalid")
    self:StopMixTransition()
    return
  end
  self.MixElapsedTime = self.MixElapsedTime + DeltaTime
  local Alpha = math.min(1, self.MixElapsedTime / self.MixDuration)
  if self.MixPreviousWidget then
    self.MixPreviousWidget:SetRenderOpacity(1 - Alpha)
  end
  if self.MixNextWidget and self.CurrentSequenceType == "opening" then
    self.MixNextWidget:SetRenderOpacity(Alpha)
  end
  if Alpha >= 1 then
    self:OnMixTransitionFinish()
  end
end

function c_UMG_Scenario_MultiImage:OnMixTransitionFinish()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnMixTransitionFinish - type=" .. (self.CurrentSequenceType or "nil"))
  local PreviousWidget = self.MixPreviousWidget
  local NextWidget = self.MixNextWidget
  self:StopMixTransition()
  if PreviousWidget then
    PreviousWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    PreviousWidget:SetRenderOpacity(1)
  end
  if NextWidget then
    NextWidget:SetRenderOpacity(1)
  end
  if self.CurrentSequenceType == "transition" then
    self.CurrentImageIndex = self.CurrentImageIndex + 1
    self:StartNextImageTimer()
  elseif self.CurrentSequenceType == "closing" then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self:StartNextImageTimer()
  end
end

function c_UMG_Scenario_MultiImage:StopMixTransition()
  if self.MixCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.MixCoreTickHandle)
    self.MixCoreTickHandle = nil
  end
  self.MixPreviousWidget = nil
  self.MixNextWidget = nil
  self.MixElapsedTime = nil
  self.MixDuration = nil
end

function c_UMG_Scenario_MultiImage:StartNextImageTimer()
  local DefaultStayTime = 2
  local StayTime = tonumber(self.ImageStayTimeArray[self.CurrentImageIndex]) or DefaultStayTime
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:StartNextImageTimer - index=" .. self.CurrentImageIndex .. " stayTime=" .. StayTime)
  self.SwitchTimerHandle = self.ViewModel:StartTimer_Callback(StayTime, self, self.OnImageStayTimeEnd, {})
  if self.IsMultiImagePaused == true then
    self:PauseMultiImageSwitch()
  end
end

function c_UMG_Scenario_MultiImage:OnImageStayTimeEnd()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:OnImageStayTimeEnd - index=" .. self.CurrentImageIndex)
  self.SwitchTimerHandle = nil
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Error("c_UMG_Scenario_MultiImage:OnImageStayTimeEnd - WidgetBP is invalid")
    return
  end
  if self.CurrentImageIndex >= self.ImageTotalCount then
    self:StartSwitchSequence(self.EndType, self.EndRate, "closing")
  else
    local SwitchType = self.SwitchTypeArray[self.CurrentImageIndex] or "White"
    local Rate = self.SwitchRateArray[self.CurrentImageIndex] or 1
    self:StartSwitchSequence(SwitchType, Rate, "transition")
  end
end

function c_UMG_Scenario_MultiImage:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:CloseScenarioWidget")
  self:CancelIconLoad()
  self:UnRegisterSummaryPopupStateChangedEvent()
  self:UnRegisterReviewOpenStateChangedEvent()
  self.IsMultiImagePaused = false
  if self.SwitchTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.SwitchTimerHandle)
    self.SwitchTimerHandle = nil
  end
  self:StopMixTransition()
  self.CurrentPlayingAnimName = nil
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:CloseScenarioWidget - WidgetBP is invalid, return")
    return
  end
  self.WidgetBP:StopAllAnimations()
  self:HideAllImages()
  local CommonOutAnim = self.WidgetBP.Common_Out
  if not CommonOutAnim then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:CloseScenarioWidget - Common_Out animation not found, set Collapsed and return")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local AnimEndTime = CommonOutAnim:GetEndTime()
  self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:CloseScenarioWidget - play Common_Out")
  self.WidgetBP:PlayAnimation(CommonOutAnim)
end

function c_UMG_Scenario_MultiImage:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_MultiImage:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_MultiImage:AnimCommonOutPlayEnd - self.WidgetBP:SetVisibility - Collapsed")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_MultiImage:OnHidden()
end

return c_UMG_Scenario_MultiImage
