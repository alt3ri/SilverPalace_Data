local lt_BW_CO_CollectionUtil = {}
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject")
local CollectionStatus = SubModuleConfig.EnmCollectionStatus
lt_BW_CO_CollectionUtil.DYNAMIC_BEGIN_UID = SubModuleConfig.DYNAMIC_BEGIN_UID

function lt_BW_CO_CollectionUtil.IsLockedStatus(InStatus)
  return InStatus == CollectionStatus.ECS_LOCK
end

function lt_BW_CO_CollectionUtil.IsCanCollectStatus(InStatus)
  return InStatus == CollectionStatus.ECS_CAN_COLLECT
end

function lt_BW_CO_CollectionUtil.IsCollectedStatus(InStatus)
  return InStatus == CollectionStatus.ECS_COLLECTED
end

function lt_BW_CO_CollectionUtil.IsDestroyedStatus(InStatus)
  return InStatus == CollectionStatus.ECS_DESTROYED
end

function lt_BW_CO_CollectionUtil.IsCompletedStatus(InStatus)
  return lt_BW_CO_CollectionUtil.IsCollectedStatus(InStatus) or lt_BW_CO_CollectionUtil.IsDestroyedStatus(InStatus)
end

function lt_BW_CO_CollectionUtil.IsDynamicCollectionUID(InUniqueID)
  return nil ~= InUniqueID and InUniqueID >= lt_BW_CO_CollectionUtil.DYNAMIC_BEGIN_UID
end

function lt_BW_CO_CollectionUtil.IsStaticCollectionUID(InUniqueID)
  return nil ~= InUniqueID and InUniqueID < lt_BW_CO_CollectionUtil.DYNAMIC_BEGIN_UID
end

return lt_BW_CO_CollectionUtil
