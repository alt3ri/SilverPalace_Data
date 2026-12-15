local gsd_Job_Base = {}

function gsd_Job_Base:IsFinished()
  return false
end

function gsd_Job_Base:OnCoreTick(DeltaTime)
end

function gsd_Job_Base:OnUnInitialize()
end

function gsd_Job_Base:GetShowString()
  return ""
end

return gsd_Job_Base
