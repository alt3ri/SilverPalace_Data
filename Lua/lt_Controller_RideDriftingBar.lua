local lt_Controller_RideDriftingBar = {}

function lt_Controller_RideDriftingBar:OnConstruct(WidgetBP, ParentController)
  self.WidgetBP = WidgetBP
  self.ParentController = ParentController
  self.RideSystem = self.ParentController:GetSubModuleSystem("HorseRiding")
  self.OnBoostBuffRankChangeHandle = self.RideSystem.OnBoostRankChanged:Register(self, self.OnBoostBuffRankChange)
  self.OnRideDriftChangedHandle = self.RideSystem.OnRideDriftChanged:Register(self, self.OnDriftStateChanged)
  self.OnRidingChangedHandle = self.RideSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  self.AudioIdTab = {
    14169,
    14175,
    14171,
    14170
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.DriftLevelWidgetList = {}
  local MaxDriftLevel = 3
  for i = 1, MaxDriftLevel do
    local DriftLevelWidgetList = {}
    for j = 1, i do
      local Prefix = "DriftLevel"
      local Suffix = "_" .. i .. "_" .. j
      local WidgetName = Prefix .. Suffix
      local DriftLevelWidget = self.WidgetBP[WidgetName]
      if DriftLevelWidget then
        DriftLevelWidgetList[#DriftLevelWidgetList + 1] = DriftLevelWidget
      end
    end
    self.DriftLevelWidgetList[#self.DriftLevelWidgetList + 1] = DriftLevelWidgetList
  end
end

function lt_Controller_RideDriftingBar:OnDestruct()
  self.RideSystem.OnBoostRankChanged:UnRegister(self.OnBoostBuffRankChangeHandle)
  self.RideSystem.OnRideDriftChanged:UnRegister(self.OnRideDriftChangedHandle)
  self.RideSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function lt_Controller_RideDriftingBar:OnRidingChanged(bIsRiding)
  if bIsRiding then
    self.WidgetBP:StopAllAnimations()
    self:PlayAnimation("Reset")
    self.ParentController:SetWidgetBindingDataUseName("DriftVis", UE.ESlateVisibility.Collapsed)
  end
end

function lt_Controller_RideDriftingBar:PlayAnimation(AnimationName)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = AnimationName
  }
  if self[AnimationName .. "_OnAnimationEnd"] then
    Args.LuaObject = self
    Args.Callback = self[AnimationName .. "_OnAnimationEnd"]
  end
  self.ParentController:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function lt_Controller_RideDriftingBar:StopAnimation(AnimationName)
  self.ParentController:StopUserWidgetAnimation(self.WidgetBP, AnimationName)
end

function lt_Controller_RideDriftingBar:OnDriftStateChanged(bIsDrifting)
  if bIsDrifting then
    self.ParentController:SetWidgetBindingDataUseName("WidgetSwitcher_DriftLevel", 0)
    self.WidgetBP:StopAllAnimations()
    self:StopAnimation("Common_Out_2")
    self:StopAnimation("DriftRelease")
    self:PlayAnimation("Reset")
    self.ParentController:SetWidgetBindingDataUseName("DriftVis", UE.ESlateVisibility.SelfHitTestInvisible)
    self.StartDriftingAudioID = _SP.AudioUtil.PlayAudioAt2DSync(14169)
    self:PlayAnimation("Common_In_2")
  else
    self:PlayAnimation("Reset")
    if self.StartDriftingAudioID then
      _SP.AudioUtil.StopPlayAudio(self.StartDriftingAudioID)
      self.StartDriftingAudioID = nil
    end
    if self.RideSystem.CurBoostBuffRank < 1 then
      self:PlayAnimation("Common_Out_2")
      _SP.AudioUtil.PlayAudioAt2DSync(14175)
    else
      _SP.AudioUtil.PlayAudioAt2DSync(14171)
      self:PlayAnimation("DriftRelease")
      local DriftLevelWidgetList = self.DriftLevelWidgetList[self.RideSystem.CurBoostBuffRank]
      if DriftLevelWidgetList then
        for index, DriftLevelWidget in ipairs(DriftLevelWidgetList) do
          DriftLevelWidget:StopAnimation(DriftLevelWidget.DriftLevelChange)
          DriftLevelWidget:PlayAnimation(DriftLevelWidget.DriftLevelDecrease)
        end
      end
    end
  end
end

function lt_Controller_RideDriftingBar:OnBoostBuffRankChange(CurBoostBuffRank, PrevBoostBuffRank)
  if not self.RideSystem.bIsDrifting then
    return
  end
  if CurBoostBuffRank >= 0 then
    self.ParentController:SetWidgetBindingDataUseName("WidgetSwitcher_DriftLevel", CurBoostBuffRank)
    if PrevBoostBuffRank < CurBoostBuffRank then
      self:PlayAnimation("DriftLevelUpgrade")
      local DriftLevelWidgetList = self.DriftLevelWidgetList[CurBoostBuffRank]
      if DriftLevelWidgetList then
        for index, DriftLevelWidget in ipairs(DriftLevelWidgetList) do
          DriftLevelWidget:PlayAnimation(DriftLevelWidget.DriftLevelChange)
        end
      end
      if 3 == CurBoostBuffRank and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.DriftMax) then
        self:PlayAnimation("DriftMax")
      end
      _SP.AudioUtil.PlayAudioAt2DSync(14170)
    end
  end
end

function lt_Controller_RideDriftingBar:Common_Out_2_OnAnimationEnd()
  self.ParentController:SetWidgetBindingDataUseName("DriftVis", UE.ESlateVisibility.Collapsed)
end

function lt_Controller_RideDriftingBar:DriftRelease_OnAnimationEnd()
  self:PlayAnimation("Common_Out_2")
end

return lt_Controller_RideDriftingBar
