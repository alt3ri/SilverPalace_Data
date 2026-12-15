local lt_UIC_Controller_Countdown = {}

function lt_UIC_Controller_Countdown:OnConstruct(CountdownSystem, DelegateID, Tag, RedTime)
  self.CountdownSystem = CountdownSystem
  self.DelegateID = DelegateID
  self.Tag = Tag
  self.RedTime = RedTime or 10
  self.Time = 0
  self.bActive = false
end

function lt_UIC_Controller_Countdown:OnDestruct()
end

function lt_UIC_Controller_Countdown:SetTime(Time)
  if not Time or math.abs(Time - self.Time) < 0.02 then
    return
  end
  self.Time = Time
  self.CountdownSystem:SetTimeByDelegateID(self.DelegateID, Time)
end

function lt_UIC_Controller_Countdown:Activate()
  if self.bActive then
    return
  end
  self.bActive = true
  self.CountdownSystem:ActiveControllerByDelegateID(self.DelegateID)
end

function lt_UIC_Controller_Countdown:DeActivate()
  if not self.bActive then
    return
  end
  self.bActive = false
  self.CountdownSystem:DeActivateControllerByDelegateID(self.DelegateID)
end

function lt_UIC_Controller_Countdown:Release()
  self.CountdownSystem:ReleaseControllerByDelegateID(self.DelegateID)
end

return lt_UIC_Controller_Countdown
