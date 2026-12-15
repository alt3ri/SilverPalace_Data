local HouseRegionConfig = require("Module/CommonSubModule/SubModule_HouseRegion/SMC_Common_HouseRegion")
local HouseItemInstanceTemplate = require("Module/CommonSubModule/SubModule_HouseRegion/Instance/lt_CSM_HR_HouseItemInstance")
local lt_CSM_HR_HouseContainerInstance = {}

function lt_CSM_HR_HouseContainerInstance:OnConstruct()
end

function lt_CSM_HR_HouseContainerInstance:Initialize(InOwnerSystem, InInstanceId, InData, InState)
  self.InstanceId = InInstanceId
  self.Data = InData
  self.OwnerSystem = InOwnerSystem
  self.State = InState
  self.SubState = HouseRegionConfig.EHouseSubState.None
  self:InitSubState(self.State)
  self.ItemInstances = nil
  self.LockItemInstanceID = nil
  self:SpawnHouseItems()
  if self.State == UE.ESPHouseItemState.ToBeOpened then
    self:SetSubState(HouseRegionConfig.EHouseSubState.FinishBuy)
  elseif self.State == UE.ESPHouseItemState.Opening then
    self:SetSubState(HouseRegionConfig.EHouseSubState.FinishOpening)
  end
end

function lt_CSM_HR_HouseContainerInstance:Destroy()
  for _, ItemInst in ipairs(self.ItemInstances or {}) do
    ItemInst:Uninitialize()
    self.OwnerSystem:ReturnItemLuaObjectToPool(ItemInst)
  end
  self.ItemInstances = nil
end

function lt_CSM_HR_HouseContainerInstance:OnCoreTick(Delta)
  local ItemCount = #self.ItemInstances
  for ItemIdx = 1, ItemCount do
    self.ItemInstances[ItemIdx]:OnCoreTick(Delta)
  end
end

function lt_CSM_HR_HouseContainerInstance:SpawnHouseItems()
  if self.ItemInstances then
    return
  end
  self.ItemInstances = {}
  for _, ItemData in ipairs(self.Data.Items) do
    if ItemData:CanExist(self.State) then
      local ItemInst = self.OwnerSystem:GetItemLuaObjectFromPool()
      ItemInst:Initialize(self.OwnerSystem, ItemData, self)
      ItemInst:UpdateHouseState(UE.ESPHouseItemState.None, self.State)
      table.insert(self.ItemInstances, ItemInst)
    end
  end
  return self.ItemInstances
end

function lt_CSM_HR_HouseContainerInstance:UpdateHouseState(InNewState)
  if self.State ~= InNewState then
    for ItemInstanceIdx = #self.ItemInstances, 1, -1 do
      local HouseItemInstance = self.ItemInstances[ItemInstanceIdx]
      if not HouseItemInstance:CanExist(InNewState) and HouseItemInstance.ItemData.Id ~= self.LockItemInstanceID then
        HouseItemInstance:Uninitialize()
        self.OwnerSystem:ReturnItemLuaObjectToPool(HouseItemInstance)
        table.remove(self.ItemInstances, ItemInstanceIdx)
      end
    end
    local OldState = self.State
    self.State = InNewState
    
    local function ItemInstanceCheckLambda(v, CheckId)
      return v.ItemData.Id == CheckId
    end
    
    for _, ItemData in ipairs(self.Data.Items) do
      if ItemData:CanExist(InNewState) and not _SP.SPUtil.TableContains(self.ItemInstances, ItemData.Id, ItemInstanceCheckLambda) then
        local ItemInst = self.OwnerSystem:GetItemLuaObjectFromPool()
        ItemInst:Initialize(self.OwnerSystem, ItemData, self)
        table.insert(self.ItemInstances, ItemInst)
      end
    end
    for _, ItemInstance in ipairs(self.ItemInstances) do
      ItemInstance:UpdateHouseState(OldState, InNewState)
    end
  end
end

function lt_CSM_HR_HouseContainerInstance:GetHouseLocation()
  local HouseLocation = self.Data.Position
  local SelectIdx = 0
  local MinExistPhase = 1 << UE.ESPHouseItemState.ESPHouseItemState_MAX
  local ExistPhase_None = UE.ESPHouseItemState.None
  for Index, ItemInstance in ipairs(self.ItemInstances) do
    local ItemData = ItemInstance.ItemData
    if ItemData.bIsBillboard and MinExistPhase > ItemData.ExistPhases and ItemData.ExistPhases ~= ExistPhase_None then
      SelectIdx = Index
      MinExistPhase = ItemData.ExistPhases
    end
  end
  if SelectIdx > 0 then
    local NavSystem = self.OwnerSystem:GetSubModuleOtherSystem("HouseRegionNavSystem")
    local ItemData = self.ItemInstances[SelectIdx].ItemData
    HouseLocation = NavSystem:ConvertWorldLocation(ItemData.WorldLocation, ItemData.WorldRotator, ItemData.InteractPointOffset)
  end
  return HouseLocation
end

function lt_CSM_HR_HouseContainerInstance:IsCentral()
  local HouseType = self.Data.ImportanceType
  return HouseType == _SP.CommonEnumType.EnmHouseType.Central
end

function lt_CSM_HR_HouseContainerInstance:NotIsSurround()
  local HouseType = self.Data.ImportanceType
  return HouseType ~= _SP.CommonEnumType.EnmHouseType.Surround
end

function lt_CSM_HR_HouseContainerInstance:FindItemInstanceByObjectInstanceID(InteractingObjectInstanceID)
  for _, ItemInstance in ipairs(self.ItemInstances) do
    if ItemInstance.InteractingObjectInstanceID == InteractingObjectInstanceID then
      return ItemInstance
    end
  end
  return nil
end

function lt_CSM_HR_HouseContainerInstance:StartBuyHouse()
  self:SetSubState(HouseRegionConfig.EHouseSubState.Buying)
  self.LockItemInstanceID = self.OwnerSystem:GetFocusHouseSubItemID()
  assert(self.LockItemInstanceID > 0)
  for _, ItemInstance in ipairs(self.ItemInstances) do
    ItemInstance:StartBuyHouse()
  end
end

function lt_CSM_HR_HouseContainerInstance:FinishBuyHouse()
  self:SetSubState(HouseRegionConfig.EHouseSubState.FinishBuy)
  local PendingRemoveIdx = -1
  for Index, ItemInstance in ipairs(self.ItemInstances) do
    if ItemInstance.ItemData.Id ~= self.LockItemInstanceID or ItemInstance:CanExist(self.State) then
      ItemInstance:FinishBuyHouse()
    else
      if -1 ~= PendingRemoveIdx then
        _SP.Logger.LogError("lt_CSM_HR_HouseContainerInstance:FinishBuyHouse, repeat found idx, pending idx:%d, now idx:", PendingRemoveIdx, Index)
      end
      PendingRemoveIdx = Index
    end
  end
  if PendingRemoveIdx > 0 then
    local RemoveItemInst = self.ItemInstances[PendingRemoveIdx]
    RemoveItemInst:Uninitialize()
    self.OwnerSystem:ReturnItemLuaObjectToPool(RemoveItemInst)
    table.remove(self.ItemInstances, PendingRemoveIdx)
  end
  self.LockItemInstanceID = nil
end

function lt_CSM_HR_HouseContainerInstance:StartOpening()
  self:SetSubState(HouseRegionConfig.EHouseSubState.Opening)
end

function lt_CSM_HR_HouseContainerInstance:FinishOpening()
  self:SetSubState(HouseRegionConfig.EHouseSubState.FinishOpening)
end

function lt_CSM_HR_HouseContainerInstance:SetSubState(InSubState)
  if self.SubState ~= InSubState then
    local OldSubState = self.SubState
    self.SubState = InSubState
    self.OwnerSystem.OnHouseSubStateChanged:Broadcast(self.Data.Id, OldSubState, self.SubState)
  end
end

function lt_CSM_HR_HouseContainerInstance:InitSubState(InState)
  if InState == UE.ESPHouseItemState.ToBeOpened then
    self.SubState = HouseRegionConfig.EHouseSubState.FinishBuy
  elseif InState == UE.ESPHouseItemState.Opening then
    self.SubState = HouseRegionConfig.EHouseSubState.FinishOpening
  end
end

function lt_CSM_HR_HouseContainerInstance:SetDisableShowReason(InDisableReason, bAddOrRemove)
  for _, HouseItemInst in ipairs(self.ItemInstances) do
    HouseItemInst:SetDisableShowReason(InDisableReason, bAddOrRemove)
  end
end

return lt_CSM_HR_HouseContainerInstance
