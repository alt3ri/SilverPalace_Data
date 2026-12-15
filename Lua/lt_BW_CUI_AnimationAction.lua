local lt_BW_CUI_AnimationAction = {}

function lt_BW_CUI_AnimationAction:OnConstruct(Widget, AnimationName, bReverse, CallbackType, CallbackParam, CallbackObject)
  self.Widget = Widget
  self.AnimationName = AnimationName or ""
  self.bReverse = bReverse or false
  self.bIsPlaying = false
  self.bIsFinished = false
  self.StartTime = 0
  self.CurrentTime = 0
  self.AnimationDuration = self.AnimationName == "" and 0.1 or 0
  self.CallbackType = CallbackType
  self.CallbackParam = CallbackParam
  self.CallbackObject = CallbackObject
  self.bCallbackExecuted = false
end

function lt_BW_CUI_AnimationAction:UpdateStep(DeltaTime)
  if not self.bIsPlaying then
    self:StartAnimation()
    self.bIsPlaying = true
    self.StartTime = 0
    self.CurrentTime = 0
    if self.AnimationName == "" then
      self.AnimationDuration = 0.1
    else
      self.AnimationDuration = self.Widget[self.AnimationName]:GetEndTime()
    end
  end
  if self.bIsFinished then
    return 1
  end
  self.CurrentTime = self.CurrentTime + DeltaTime
  local Progress = self.CurrentTime / self.AnimationDuration
  if Progress >= 1 then
    self.bIsFinished = true
    return 1
  end
  return Progress
end

function lt_BW_CUI_AnimationAction:StartAnimation()
  if self.Widget then
    self.Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.AnimationName ~= "" then
      if self.bReverse then
        self.Widget:PlayAnimationReverse(self.Widget[self.AnimationName])
      else
        self.Widget:PlayAnimation(self.Widget[self.AnimationName])
      end
    end
  end
  self:ExecuteCallback()
end

function lt_BW_CUI_AnimationAction:OnUpdate(Alpha, CurValue)
  if Alpha >= 1 then
    self.bIsFinished = true
  end
end

function lt_BW_CUI_AnimationAction:ExecuteCallback()
  if self.bCallbackExecuted then
    return
  end
  if not (self.CallbackType and self.CallbackObject) or not self.CallbackParam then
    return
  end
  self.bCallbackExecuted = true
  if self.Widget and self.CallbackObject and self.CallbackObject.CaseUISys then
    self.CallbackObject.CaseUISys:SetCurrentFocusedWidget(self.Widget)
  end
  if self.CallbackType == "Conclusion" then
    _SP.AudioUtil.PlayAudioAt2DSync(14333)
    if self.CallbackObject.ShowConclusionNode then
      self.CallbackObject:ShowConclusionNode(self.CallbackParam)
      _SP.Logger.LogFormat("lt_BW_CUI_AnimationAction:ExecuteCallback - \232\176\131\231\148\168ShowConclusionNode\239\188\140ConclusionID: %d", self.CallbackParam)
    end
  elseif self.CallbackType == "Clue" then
    _SP.AudioUtil.PlayAudioAt2DSync(14332)
    if self.CallbackObject.ShowClueNode then
      self.CallbackObject:ShowClueNode(self.CallbackParam)
      _SP.Logger.LogFormat("lt_BW_CUI_AnimationAction:ExecuteCallback - \232\176\131\231\148\168ShowClueNode\239\188\140ClueID: %d", self.CallbackParam)
    end
  elseif self.CallbackType == "AddBtn" and self.CallbackObject.InitSingleAddBtn then
    self.CallbackObject:InitSingleAddBtn(self.CallbackParam)
    _SP.Logger.LogFormat("lt_BW_CUI_AnimationAction:ExecuteCallback - \232\176\131\231\148\168InitSingleAddBtn\239\188\140AddBtnID: %d", self.CallbackParam)
  end
end

function lt_BW_CUI_AnimationAction:UnInitialize()
  if self.Widget and self.AnimationName ~= "" then
    self.Widget:StopAnimation(self.AnimationName)
  end
  self.bIsPlaying = false
  self.bIsFinished = false
end

return lt_BW_CUI_AnimationAction
