local s_CSM_CR_ChooseRewardSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CR_ChooseRewardSystem:OnConstruct(waitingList)
end

function s_CSM_CR_ChooseRewardSystem:OnInitialize(waitingList)
  self.CanChooseRewardList = {}
  self.HasChooseRewardIndexMap = {}
  self.CanChooseMaxCount = 0
end

function s_CSM_CR_ChooseRewardSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CR_ChooseRewardSystem:OnActive()
end

function s_CSM_CR_ChooseRewardSystem:OnClear(waitingList)
end

function s_CSM_CR_ChooseRewardSystem:OnUnInitialize()
end

function s_CSM_CR_ChooseRewardSystem:SetChooseRewardInfo(CanChooseRewardList, HasChooseRewardIndexList, CanChooseMaxCount)
  self.CanChooseRewardList = CanChooseRewardList or {}
  self.HasChooseRewardIndexMap = {}
  for k, v in pairs(HasChooseRewardIndexList or {}) do
    self.HasChooseRewardIndexMap[v] = true
  end
  self.CanChooseMaxCount = CanChooseMaxCount or 0
end

function s_CSM_CR_ChooseRewardSystem:SetCallback(OnConfirmDelegate, OnCancelDelegate)
  self.OnConfirmDelegate = OnConfirmDelegate
  self.OnCancelDelegate = OnCancelDelegate
end

function s_CSM_CR_ChooseRewardSystem:TryDoConfirmCallback()
  local ChooseIndexList = {}
  for k, v in pairs(self.HasChooseRewardIndexMap or {}) do
    ChooseIndexList[#ChooseIndexList + 1] = k
  end
  if self.OnConfirmDelegate and type(self.OnConfirmDelegate) == "function" then
    self.OnConfirmDelegate(ChooseIndexList)
  end
end

function s_CSM_CR_ChooseRewardSystem:TryDoCancelCallback()
  if self.OnCancelDelegate and type(self.OnCancelDelegate) == "function" then
    self.OnCancelDelegate()
  end
end

function s_CSM_CR_ChooseRewardSystem:ClearChooseMap()
  self.HasChooseRewardIndexMap = {}
end

function s_CSM_CR_ChooseRewardSystem:GetCanChooseRewardList()
  return self.CanChooseRewardList
end

function s_CSM_CR_ChooseRewardSystem:GetCanChooseMaxCount()
  return self.CanChooseMaxCount
end

function s_CSM_CR_ChooseRewardSystem:SetRewardIndexChoose(RewardIndex, bChoose)
  if not self.HasChooseRewardIndexMap then
    self.HasChooseRewardIndexMap = {}
  end
  if bChoose then
    self.HasChooseRewardIndexMap[RewardIndex] = true
  else
    self.HasChooseRewardIndexMap[RewardIndex] = nil
  end
end

function s_CSM_CR_ChooseRewardSystem:IsRewardChosen(RewardIndex)
  if not self.HasChooseRewardIndexMap then
    return false
  end
  return self.HasChooseRewardIndexMap[RewardIndex]
end

function s_CSM_CR_ChooseRewardSystem:HasChooseRewardCount()
  local Count = 0
  for k, v in pairs(self.HasChooseRewardIndexMap or {}) do
    if k and k > 0 and true == v then
      Count = Count + 1
    end
  end
  return Count
end

return s_CSM_CR_ChooseRewardSystem
