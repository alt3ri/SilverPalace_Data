local ConflictSourceBase = {}
ConflictSourceBase.__index = ConflictSourceBase
local SMC = require("Module/CommonSubModule/SubModule_InstanceConflict/SMC_Common_InstanceConflict")
ConflictSourceBase.Priority = SMC.Priority
ConflictSourceBase.DisableCache = false

function ConflictSourceBase:OnInitialize(arbitrator)
end

function ConflictSourceBase:OnUnInitialize()
end

function ConflictSourceBase:GetNPCType()
  error("ConflictSourceBase:GetNPCType() not implemented")
end

function ConflictSourceBase:GetInstancePriority(instanceID)
  return ConflictSourceBase.Priority.None
end

function ConflictSourceBase:RegisterOnPriorityChanged(callback)
end

function ConflictSourceBase:UnregisterOnPriorityChanged(bindID)
end

function ConflictSourceBase:New()
  local instance = setmetatable({}, self)
  instance.__index = instance
  return instance
end

return ConflictSourceBase
