local SM_Common_FriendUICommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FriendUICommon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FriendUICommon/SMC_Common_FriendUICommon"):New()
SM_Common_FriendUICommon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FriendUICommon/SL_Common_FriendUICommon"):New()

function SM_Common_FriendUICommon:OnInitialize(MainModuleConfig)
end

function SM_Common_FriendUICommon:OnUnInitialize()
end

function SM_Common_FriendUICommon:GetFriendUICommonSystem()
  return self:GetSubModuleSystem("FriendUICommon")
end

function SM_Common_FriendUICommon:GetSortedFriendList(SortID, SortOrder, SearchKeyword)
  local System = self:GetFriendUICommonSystem()
  if not System or not System.GetSortedFriendList then
    _SP.Logger.LogWarn("[SM_Common_FriendUICommon:GetSortedFriendList] FriendUICommon system missing")
    return {}
  end
  return System:GetSortedFriendList(SortID, SortOrder, SearchKeyword)
end

function SM_Common_FriendUICommon:GetSortedRecommendedFriendList(SortID, SortOrder)
  local System = self:GetFriendUICommonSystem()
  if not System or not System.GetSortedRecommendedFriendList then
    _SP.Logger.LogWarn("[SM_Common_FriendUICommon:GetSortedRecommendedFriendList] FriendUICommon system missing")
    return {}
  end
  return System:GetSortedRecommendedFriendList(SortID, SortOrder)
end

function SM_Common_FriendUICommon:GetSortedPSFriendList(SortID, SortOrder, SearchKeyword)
  local System = self:GetFriendUICommonSystem()
  if not System or not System.GetSortedPSFriendList then
    _SP.Logger.LogWarn("[SM_Common_FriendUICommon:GetSortedPSFriendList] FriendUICommon system missing")
    return {}
  end
  return System:GetSortedPSFriendList(SortID, SortOrder, SearchKeyword)
end

function SM_Common_FriendUICommon:MergeFriendListPreserveOrder(OldList, FullSortedList)
  local System = self:GetFriendUICommonSystem()
  if not System or not System.MergeFriendListPreserveOrder then
    _SP.Logger.LogWarn("[SM_Common_FriendUICommon:MergeFriendListPreserveOrder] FriendUICommon system missing")
    return FullSortedList or {}
  end
  return System:MergeFriendListPreserveOrder(OldList, FullSortedList)
end

function SM_Common_FriendUICommon:GetSortedFriendApplyList(SortID, SortOrder)
  local System = self:GetFriendUICommonSystem()
  if not System or not System.GetSortedFriendApplyList then
    _SP.Logger.LogWarn("[SM_Common_FriendUICommon:GetSortedFriendApplyList] FriendUICommon system missing")
    return {}
  end
  return System:GetSortedFriendApplyList(SortID, SortOrder)
end

function SM_Common_FriendUICommon:RegisterOnFriendListItemInfoUpdateDelegate(LuaObject, Callback, ...)
  local System = self:GetFriendUICommonSystem()
  if not System or not System.RegisterOnFriendListItemInfoUpdateDelegate then
    _SP.Logger.LogWarn("[SM_Common_FriendUICommon:RegisterOnFriendListItemInfoUpdateDelegate] FriendUICommon system missing")
    return nil
  end
  return System:RegisterOnFriendListItemInfoUpdateDelegate(LuaObject, Callback, ...)
end

function SM_Common_FriendUICommon:UnRegisterOnFriendListItemInfoUpdateDelegate(BindID)
  if nil == BindID then
    return
  end
  local System = self:GetFriendUICommonSystem()
  if System and System.UnRegisterOnFriendListItemInfoUpdateDelegate then
    System:UnRegisterOnFriendListItemInfoUpdateDelegate(BindID)
  end
end

function SM_Common_FriendUICommon:NotifyFriendListItemInfoUpdate()
  local System = self:GetFriendUICommonSystem()
  if System and System.NotifyFriendListItemInfoUpdate then
    System:NotifyFriendListItemInfoUpdate()
  end
end

return SM_Common_FriendUICommon
