local lt_UIC_Controller_TraceInfo = {}

function lt_UIC_Controller_TraceInfo:OnConstruct(TraceInfoSystem, DelegateID, Tag, IconName)
  self.TraceInfoSystem = TraceInfoSystem
  self.DelegateID = DelegateID
  self.Tag = Tag
  self.bActive = false
  self.IconName = IconName
  self.TextArgs = {}
end

function lt_UIC_Controller_TraceInfo:OnDestruct()
end

function lt_UIC_Controller_TraceInfo:SetIconName(IconName)
  self.IconName = IconName
  self.TraceInfoSystem:SetIconNameByDelegateID(self.DelegateID, IconName)
end

function lt_UIC_Controller_TraceInfo:SetTextByTransID(...)
  self.TextArgs = {
    ...
  }
  self.TraceInfoSystem:SetTextByDelegateID(self.DelegateID, ...)
end

function lt_UIC_Controller_TraceInfo:PlayAnimation(AnimationName, ...)
  self.TraceInfoSystem:PlayAnimationByDelegateID(self.DelegateID, AnimationName, ...)
end

function lt_UIC_Controller_TraceInfo:Activate()
  if self.bActive then
    return
  end
  self.bActive = true
  self.TraceInfoSystem:ActiveControllerByDelegateID(self.DelegateID)
end

function lt_UIC_Controller_TraceInfo:DeActivate()
  if not self.bActive then
    return
  end
  self.bActive = false
  self.TraceInfoSystem:DeActivateControllerByDelegateID(self.DelegateID)
end

function lt_UIC_Controller_TraceInfo:Release()
  self.TraceInfoSystem:ReleaseControllerByDelegateID(self.DelegateID)
end

return lt_UIC_Controller_TraceInfo
