local s_BW_CO_CollectionUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefixStr = "[CollectionObjSystem][UI]"
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject")
local Util = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_CollectionUtil")

local function IsEmptyIconValue(Value)
  return nil == Value or "" == Value or 0 == Value
end

function s_BW_CO_CollectionUISystem:OnConstruct()
  self.SceneWidgetCompIDToServerID = {}
  self.ServerIDToSceneWidgetCompID = {}
  self.RedeemRewardUIHandler = nil
  self:Construct_MiniMap()
end

function s_BW_CO_CollectionUISystem:OnInitialize(WaitingList)
  self:Initialize_MiniMap()
end

function s_BW_CO_CollectionUISystem:OnClear(waitingList)
  self:ClearMiniMapTags()
  self.SceneWidgetCompIDToServerID = {}
  self.ServerIDToSceneWidgetCompID = {}
  self.RedeemRewardUIHandler = nil
end

function s_BW_CO_CollectionUISystem:OnUnInitialize()
  self:UnInitialize_MiniMap()
  self.SceneWidgetCompIDToServerID = {}
  self.ServerIDToSceneWidgetCompID = {}
  self.RedeemRewardUIHandler = nil
end

function s_BW_CO_CollectionUISystem:Construct_MiniMap()
  self.MiniMapTagData = {}
  self.MapModule = nil
  self.MapSystem = nil
  self.WorldRegionModule = nil
  self.WorldCollectionSystem = nil
  self.MapSetTagBindID = nil
  self.MapRemoveTagBindID = nil
end

function s_BW_CO_CollectionUISystem:Initialize_MiniMap()
  self.SystemIndex = UE.ESPLESystemType.CollectionObjectEditMode
  self.MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  self.MapSystem = self.MapModule and self.MapModule.SubSystems.Map or nil
  self.WorldRegionModule = self.ParentSubModule.MainModule:GetSubModule("WorldRegionModule")
  self.WorldCollectionSystem = self:GetSubModuleOtherSystem("WorldCollectionSystem")
  if self.MapModule == nil or self.MapSystem == nil or self.WorldRegionModule == nil then
    self:LogWarn("Initialize_MiniMap failed, map dependencies are not ready")
    return
  end
  self.MapSetTagBindID = self.MapModule:RegisterSystemSetTagNotify(self.SystemIndex, self, self.OnSetMapTagNotify)
  self.MapRemoveTagBindID = self.MapModule:RegisterSystemRemoveTagNotify(self.SystemIndex, self, self.OnRemoveMapTagNotify)
end

function s_BW_CO_CollectionUISystem:UnInitialize_MiniMap()
  self:ClearMiniMapTags()
  if self.MapModule ~= nil and nil ~= self.MapSetTagBindID then
    self.MapModule:UnRegisterSystemSetTagNotify(self.SystemIndex, self.MapSetTagBindID)
    self.MapSetTagBindID = nil
  end
  if self.MapModule ~= nil and nil ~= self.MapRemoveTagBindID then
    self.MapModule:UnRegisterSystemRemoveTagNotify(self.SystemIndex, self.MapRemoveTagBindID)
    self.MapRemoveTagBindID = nil
  end
  self.MapModule = nil
  self.MapSystem = nil
  self.WorldRegionModule = nil
  self.WorldCollectionSystem = nil
end

function s_BW_CO_CollectionUISystem:GetMiniMapTagData(InCollectionID, bCheckStatus)
  if nil == InCollectionID then
    return nil
  end
  local WorldCollectionSystem = self.WorldCollectionSystem or self:GetSubModuleOtherSystem("WorldCollectionSystem")
  if nil == WorldCollectionSystem then
    return nil
  end
  self.WorldCollectionSystem = WorldCollectionSystem
  local StaticItemInfo = WorldCollectionSystem:GetStaticItemInfo(InCollectionID)
  if nil == StaticItemInfo then
    return nil
  end
  if false ~= bCheckStatus and Util.IsCompletedStatus(StaticItemInfo.status) then
    return nil
  end
  local WorldCollectObjTable = WorldCollectionSystem.WorldCollectObjTable
  local CollectionObjectTable = WorldCollectionSystem.CollectionObjectTable
  if nil == WorldCollectObjTable or nil == CollectionObjectTable then
    return nil
  end
  local WorldData = WorldCollectObjTable[InCollectionID]
  if nil == WorldData then
    return nil
  end
  local CollectionConfig = CollectionObjectTable[WorldData.TemplateID]
  if nil == CollectionConfig or nil == CollectionConfig.IconID then
    return nil
  end
  local CollectionObjectIconInfoTable = _SP.DataManager.DBConfig.TableType.C_CollectionObjectIconInfo
  local IconConfig = _SP.DataManager:GetTableRowByID(CollectionObjectIconInfoTable, CollectionConfig.IconID)
  if nil == IconConfig or nil == IconConfig.TagType or nil == IconConfig.MapIconID then
    return nil
  end
  local BlockID = WorldData.ClientBlockID
  local WorldID = self.WorldRegionModule and self.WorldRegionModule:GetWorldID(BlockID) or nil
  if nil == WorldID then
    return nil
  end
  local Location = StaticItemInfo.location
  if nil == Location then
    return nil
  end
  return {
    WorldID = WorldID,
    TagType = IconConfig.TagType,
    TagID = WorldData.ID,
    BlockID = BlockID,
    Location = Location,
    MapIconID = IconConfig.MapIconID
  }
end

function s_BW_CO_CollectionUISystem:SetCollectionObjectMapTag(InCollectionID)
  local TagData = self:GetMiniMapTagData(InCollectionID, true)
  if nil == TagData or nil == self.MapModule or nil == self.MapSystem then
    return
  end
  local Param = self.MapSystem:GetTagParam()
  Param.SystemIndex = self.SystemIndex
  Param.LocationX = TagData.Location.x
  Param.LocationY = TagData.Location.y
  Param.LocationZ = TagData.Location.z
  Param.SubRegionID = TagData.BlockID
  Param.IconID = TagData.MapIconID
  self.MapModule:SetTagData(TagData.WorldID, TagData.TagType, TagData.TagID, Param)
  self.MiniMapTagData[TagData.TagID] = {
    WorldID = TagData.WorldID,
    TagType = TagData.TagType
  }
end

function s_BW_CO_CollectionUISystem:RemoveCollectionObjectMapTag(InCollectionID)
  local CachedTagData = self.MiniMapTagData[InCollectionID]
  local TagData = CachedTagData or self:GetMiniMapTagData(InCollectionID, false)
  if nil ~= TagData and nil ~= self.MapModule then
    self.MapModule:RemoveTagData(TagData.WorldID, TagData.TagType, InCollectionID)
  end
  self.MiniMapTagData[InCollectionID] = nil
end

function s_BW_CO_CollectionUISystem:ClearMiniMapTags()
  local CollectionIDs = {}
  for CollectionID, _ in pairs(self.MiniMapTagData) do
    table.insert(CollectionIDs, CollectionID)
  end
  for _, CollectionID in ipairs(CollectionIDs) do
    self:RemoveCollectionObjectMapTag(CollectionID)
  end
  self.MiniMapTagData = {}
end

function s_BW_CO_CollectionUISystem:OnSetMapTagNotify(bSetAll, InstanceIDs)
  if false ~= bSetAll then
    return
  end
  for _, InstanceID in ipairs(InstanceIDs or {}) do
    self:SetCollectionObjectMapTag(InstanceID)
  end
end

function s_BW_CO_CollectionUISystem:OnRemoveMapTagNotify(InstanceIDs)
  for _, InstanceID in ipairs(InstanceIDs or {}) do
    self:RemoveCollectionObjectMapTag(InstanceID)
  end
end

function s_BW_CO_CollectionUISystem:GetCollectionSystem()
  return self:GetSubModuleOtherSystem("CollectionSystem")
end

function s_BW_CO_CollectionUISystem:TryOpenRedeemRewardUI(InCollectionObject)
  if nil == InCollectionObject then
    return false
  end
  if InCollectionObject.FromType ~= SubModuleConfig.EnmCollectionFromType.ECOLLECT_FROM_BATTLE or nil == InCollectionObject.FromID then
    return false
  end
  local CollectionObjectTable = _SP.DataManager.DBConfig.TableType.P_CollectionTable
  local CollectionObjectConfig = _SP.DataManager:GetTableRowByID(CollectionObjectTable, InCollectionObject.TemplateID)
  if nil == CollectionObjectConfig or nil == CollectionObjectConfig.StaminaCost or CollectionObjectConfig.StaminaCost <= 0 then
    return false
  end
  self:OpenRedeemRewardUI(InCollectionObject, CollectionObjectConfig.StaminaCost, CollectionObjectConfig.StaminaType)
  return true
end

function s_BW_CO_CollectionUISystem:RegisterSceneWidgetCompID(SceneWidgetCompID, ServerID)
  if nil ~= SceneWidgetCompID and nil ~= ServerID then
    self.SceneWidgetCompIDToServerID[SceneWidgetCompID] = ServerID
    self.ServerIDToSceneWidgetCompID[ServerID] = SceneWidgetCompID
  end
end

function s_BW_CO_CollectionUISystem:UnregisterSceneWidgetCompID(SceneWidgetCompID)
  if nil ~= SceneWidgetCompID then
    local ServerID = self.SceneWidgetCompIDToServerID[SceneWidgetCompID]
    self.SceneWidgetCompIDToServerID[SceneWidgetCompID] = nil
    if nil ~= ServerID and self.ServerIDToSceneWidgetCompID[ServerID] == SceneWidgetCompID then
      self.ServerIDToSceneWidgetCompID[ServerID] = nil
    end
  end
end

function s_BW_CO_CollectionUISystem:OnCollectionObjectCreated(CollectionObject, InteractingObjectInstanceID)
  if nil == CollectionObject or not CollectionObject.HasIcon then
    if nil ~= CollectionObject then
    end
    return
  end
  local CollectionObjectConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CollectionTable, CollectionObject.TemplateID)
  if nil == CollectionObjectConfig or nil == CollectionObjectConfig.IconID then
    return
  end
  local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CollectionObjectIconInfo, CollectionObjectConfig.IconID)
  if nil == IconConfig then
    return
  end
  if IsEmptyIconValue(IconConfig.IconNameID) and IsEmptyIconValue(IconConfig.IconFuncNameID) and IsEmptyIconValue(IconConfig.IconPath) then
    return
  end
  local CollectionSystem = self:GetCollectionSystem()
  if nil == CollectionSystem or nil == CollectionSystem.ParentSubModule then
    return
  end
  local SceneWidgetSubModule = CollectionSystem.ParentSubModule.MainModule:GetSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    self:LogError("[CreateSceneIcon]SceneWidgetManager is nil")
    return
  end
  local SceneWidgetCompID = SceneWidgetSubModule:CreateSceneWidget(SubModuleConfig.SceneWidgetConfigID, UE.ESPActorType.e_at_Interacting, InteractingObjectInstanceID)
  if nil == SceneWidgetCompID then
    self:LogError(string.format("[CreateSceneIcon]CreateSceneWidget failed, ID:%d", CollectionObject.ServerID))
    return
  end
  self:RegisterSceneWidgetCompID(SceneWidgetCompID, CollectionObject.ServerID)
end

function s_BW_CO_CollectionUISystem:OnCollectionObjectDestroyed(CollectionObject)
  if nil == CollectionObject then
    return
  end
  local SceneWidgetCompID = self.ServerIDToSceneWidgetCompID[CollectionObject.ServerID]
  if nil == SceneWidgetCompID then
    return
  end
  local CollectionSystem = self:GetCollectionSystem()
  if nil ~= CollectionSystem and nil ~= CollectionSystem.ParentSubModule then
    local SceneWidgetSubModule = CollectionSystem.ParentSubModule.MainModule:GetSubModule("SceneWidgetManager")
    if nil ~= SceneWidgetSubModule then
      SceneWidgetSubModule:RequestDestroySceneWidget(SceneWidgetCompID)
    end
  end
  self:UnregisterSceneWidgetCompID(SceneWidgetCompID)
end

function s_BW_CO_CollectionUISystem:GetObjectHandleByWidgetCompID(SceneWidgetCompID)
  local ServerID = self.SceneWidgetCompIDToServerID[SceneWidgetCompID]
  if nil ~= ServerID then
    local CollectionSystem = self:GetCollectionSystem()
    local instance = CollectionSystem:GetCollectionObjByUUID(ServerID)
    if nil ~= instance and nil ~= instance.InteractingObjectHandle then
      return instance.InteractingObjectHandle
    end
  end
  return nil
end

function s_BW_CO_CollectionUISystem:GetIconInfoByComponentID(SceneWidgetCompID)
  local ServerID = self.SceneWidgetCompIDToServerID[SceneWidgetCompID]
  if nil ~= ServerID then
    local CollectionSystem = self:GetCollectionSystem()
    local instance = CollectionSystem:GetCollectionObjByUUID(ServerID)
    if nil ~= instance then
      local CollectionObjectTable = _SP.DataManager.DBConfig.TableType.P_CollectionTable
      local CollectionObjectConfig = _SP.DataManager:GetTableRowByID(CollectionObjectTable, instance.TemplateID)
      if nil ~= CollectionObjectConfig then
        local CollectionObjectIconInfoTable = _SP.DataManager.DBConfig.TableType.C_CollectionObjectIconInfo
        local CollectionObjectIconConfig = _SP.DataManager:GetTableRowByID(CollectionObjectIconInfoTable, CollectionObjectConfig.IconID)
        if nil ~= CollectionObjectIconConfig then
          return {
            IconType = CollectionObjectIconConfig.ID,
            IconPath = CollectionObjectIconConfig.IconPath,
            IconNameID = CollectionObjectIconConfig.IconNameID,
            IconFuncNameID = CollectionObjectIconConfig.IconFuncNameID,
            IconOffset = CollectionObjectIconConfig.IconOffset
          }
        end
      end
    end
  end
  return nil
end

function s_BW_CO_CollectionUISystem:OpenRedeemRewardUI(InCollectionObject, InStaminaCost, InStaminaType)
  if not InCollectionObject then
    self:LogWarn("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - InCollectionObject is nil")
    return
  end
  if not InStaminaCost then
    self:LogWarn("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - InStaminaCost is nil")
    return
  end
  InStaminaType = InStaminaType or _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
  if not InCollectionObject.FromID then
    self:Log("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - InCollectionObject.FromID is nil")
    return
  end
  local RewardShow = {}
  local CollectionObjectTable = _SP.DataManager.DBConfig.TableType.P_CollectionTable
  local CollectionObjectConfig = _SP.DataManager:GetTableRowByID(CollectionObjectTable, InCollectionObject.TemplateID)
  if nil ~= CollectionObjectConfig and nil ~= CollectionObjectConfig.DropID then
    for _, DropID in pairs(CollectionObjectConfig.DropID) do
      local DropRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID) or {}
      for _, RewardData in pairs(DropRewardShow) do
        local ItemData = _SP.SPUtil.split(RewardData, "=")
        local ItemID = tonumber(ItemData[1])
        local ItemCount = tonumber(ItemData[2])
        if nil ~= ItemID and nil ~= ItemCount then
          RewardShow[ItemID] = (RewardShow[ItemID] or 0) + ItemCount
        end
      end
    end
  end
  local CollectionSystem = self:GetCollectionSystem()
  local Args = {}
  Args.ExchangeRewardTransID = 1020000014
  Args.TitleTransID = 1020000011
  Args.DescTransID = SubModuleConfig.RedeemDescTransID[InStaminaType] or SubModuleConfig.RedeemDescTransID[_SP.DataManager.DataEnumTypeConfig.StaminaType.Common]
  Args.CancelTransID = 1020000013
  Args.StaminaType = InStaminaType
  Args.CostStaminaNum = InStaminaCost
  Args.DontExitWhenClickCancelButton = true
  Args.RewardList = {}
  for ItemID, ItemCount in pairs(RewardShow) do
    Args.RewardList[#Args.RewardList + 1] = {item_id = ItemID, item_amount = ItemCount}
  end
  
  function Args.OnConfirmExchangeDelegate(Rate)
    _SP.Logger.Log("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - Confirm Redeem Reward")
    if nil == CollectionSystem then
      self:LogWarn("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - CollectionSystem is nil")
      return
    end
    CollectionSystem:Send_CS_COLLECTION_OPERATE_Req(InCollectionObject)
  end
  
  function Args.OnCancelExchangeDelegate()
    _SP.Logger.Log("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - Cancel Redeem Reward")
    self:ShowExposeAwardGiveUpPopup(InCollectionObject)
  end
  
  function Args.OnCloseExchangeDelegate()
    _SP.Logger.Log("s_BW_CO_CollectionUISystem:OpenRedeemRewardUI - Close Redeem Reward")
    InCollectionObject:ResetOnOperateFailed()
  end
  
  self.RedeemRewardUIHandler = _SP.SystemFunctionController:SwitchMutexGroup("RedeemRewardUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "RedeemRewardUI", Args, false)
end

function s_BW_CO_CollectionUISystem:ShowExposeAwardGiveUpPopup(InCollectionObject)
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1020000016)
  args.dates = InCollectionObject
  args.confirmCallBack = self.CancelPopupOnConfirmClick
  args.cancelCallBack = self.CancelPopupOnClickCancel
  args.luaObject = self
  if nil ~= Popup then
    Popup:OnOpenDialog(args)
  end
end

function s_BW_CO_CollectionUISystem:CancelPopupOnConfirmClick(InCollectionObject)
  if self.RedeemRewardUIHandler then
    if InCollectionObject and InCollectionObject.ServerID then
      self:CancelAndDeleteCollection(InCollectionObject.ServerID)
    end
    self.RedeemRewardUIHandler:OnSystemExit()
    self.RedeemRewardUIHandler = nil
  end
end

function s_BW_CO_CollectionUISystem:CancelPopupOnClickCancel(InCollectionObject)
end

function s_BW_CO_CollectionUISystem:CancelAndDeleteCollection(InCollectionUUID)
  local CollectionSystem = self:GetCollectionSystem()
  local CollectionObject = CollectionSystem:GetCollectionObjByUUID(InCollectionUUID)
  if nil == CollectionObject then
    self:LogError(string.format("CancelAndDeleteCollection Error Not Find Object %s", tostring(InCollectionUUID)))
    return
  end
  self:Log(string.format("CancelAndDeleteCollection uuid : %s templateID : %s", tostring(InCollectionUUID), tostring(CollectionObject.TemplateID)))
  CollectionObject.Delegate_OnEnterOperateState:UnBind()
  CollectionObject:OnSimulationCompleted()
end

function s_BW_CO_CollectionUISystem:Log(LogString)
  _SP.Logger.LogWithGFrameNumber(LogPrefixStr .. " " .. LogString)
end

function s_BW_CO_CollectionUISystem:LogWarn(LogString)
  _SP.Logger.LogWarn(LogPrefixStr .. " " .. LogString)
end

function s_BW_CO_CollectionUISystem:LogError(LogString)
  _SP.Logger.LogError(LogPrefixStr .. " " .. LogString)
end

return s_BW_CO_CollectionUISystem
