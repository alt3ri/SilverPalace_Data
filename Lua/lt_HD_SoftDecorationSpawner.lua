local lt_HD_SoftDecoration_Instance = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/Instance/lt_HD_SoftDecoration_Instance")
local RequestStage = {Loading = "Loading", Creating = "Creating"}
local lt_HD_SoftDecorationSpawner = {}
lt_HD_SoftDecorationSpawner.__index = lt_HD_SoftDecorationSpawner

function lt_HD_SoftDecorationSpawner:New(Config, ObjectLoaderSystem)
  return setmetatable({
    Config = Config,
    ObjectLoader = ObjectLoaderSystem,
    NextRequestID = 0,
    ActiveRequests = {},
    bDestroyed = false
  }, lt_HD_SoftDecorationSpawner)
end

function lt_HD_SoftDecorationSpawner:SpawnAsync(Request, CallbackOwner, Callback)
  self.NextRequestID = self.NextRequestID + 1
  local RequestID = self.NextRequestID
  if self.bDestroyed or self.ObjectLoader == nil then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>SpawnAsync, ObjectLoader unavailable, bDestroyed=%s, SlotID=%s, DecorationItemID=%s, EntryID=%s, RequestID=%s", tostring(self.bDestroyed), tostring(Request and Request.Context and Request.Context.SlotID), tostring(Request and Request.DecorationItemID), tostring(Request and Request.EntryID), tostring(RequestID)))
    Callback(CallbackOwner, Request and Request.Context or nil, Request and Request.DecorationItemID or nil, nil, false)
    return RequestID
  end
  local Record = {
    RequestID = RequestID,
    Request = Request,
    CallbackOwner = CallbackOwner,
    Callback = Callback,
    Stage = RequestStage.Loading,
    LoadingHandle = nil,
    ObjectHandle = nil,
    ObjectHandleInstanceID = nil
  }
  self.ActiveRequests[RequestID] = Record
  local EntryID = Request.EntryID
  local LoadingHandle = self.ObjectLoader:LoadInteractingObject(EntryID, self.Config.SoftLoaderModuleName)
  if nil == LoadingHandle then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>SpawnAsync, failed to start entry load, EntryID=%s, SlotID=%s, DecorationItemID=%s, RequestID=%s", tostring(EntryID), tostring(Request.Context and Request.Context.SlotID), tostring(Request.DecorationItemID), tostring(RequestID)))
    self:CompleteRequest(Record, nil, false)
    return RequestID
  end
  Record.LoadingHandle = LoadingHandle
  LoadingHandle.OnLoadingOver:Bind(self, self.OnEntryLoadingOver, Record)
  LoadingHandle.OnLoadingFailed:Bind(self, self.OnEntryLoadingFailed, Record)
  if LoadingHandle:GetIsLoadingFinish() then
    self:OnEntryLoadingOver(EntryID, Record)
  end
  return RequestID
end

function lt_HD_SoftDecorationSpawner:OnEntryLoadingOver(InteractingObjectTemplateID, Record)
  if self.ActiveRequests[Record.RequestID] ~= Record or Record.Stage ~= RequestStage.Loading then
    return
  end
  self:CreateObjectForRequest(Record)
end

function lt_HD_SoftDecorationSpawner:OnEntryLoadingFailed(InteractingObjectTemplateID, Record)
  if self.ActiveRequests[Record.RequestID] ~= Record or Record.Stage ~= RequestStage.Loading then
    return
  end
  _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>OnEntryLoadingFailed, entry load failed, EntryID=%s, InteractingObjectTemplateID=%s, RequestID=%s", tostring(Record.Request.EntryID), tostring(InteractingObjectTemplateID), tostring(Record.RequestID)))
  self:CompleteRequest(Record, nil, false)
end

function lt_HD_SoftDecorationSpawner:CreateObjectForRequest(Record)
  local LoadingHandle = Record.LoadingHandle
  if nil == LoadingHandle then
    self:CompleteRequest(Record, nil, false)
    return
  end
  local ObjectHandle = LoadingHandle:CreateLoadedInteractingObject(Record.Request.Transform, 0, true)
  if nil == ObjectHandle then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>CreateObjectForRequest, create failed, EntryID=%s, SlotID=%s, DecorationItemID=%s, RequestID=%s", tostring(Record.Request.EntryID), tostring(Record.Request.Context and Record.Request.Context.SlotID), tostring(Record.Request.DecorationItemID), tostring(Record.RequestID)))
    self:CompleteRequest(Record, nil, false)
    return
  end
  Record.Stage = RequestStage.Creating
  Record.ObjectHandle = ObjectHandle
  Record.ObjectHandleInstanceID = ObjectHandle.InteractingObjectInstanceID
  ObjectHandle.Delegate_OnInteractingObjectReady:Bind(self, self.OnObjectReady, Record.RequestID)
end

function lt_HD_SoftDecorationSpawner:OnObjectReady(InteractingObjectInstanceID, RequestID)
  local Record = self.ActiveRequests[RequestID]
  if nil == Record or Record.Stage ~= RequestStage.Creating or nil == Record.ObjectHandle or Record.ObjectHandleInstanceID ~= InteractingObjectInstanceID or Record.ObjectHandle.InteractingObjectInstanceID ~= InteractingObjectInstanceID then
    return
  end
  local ObjectHandle = Record.ObjectHandle
  ObjectHandle.Delegate_OnInteractingObjectReady:UnBind()
  local ConfigSnapshot = Record.Request.ConfigSnapshot
  self:AlignObjectToSlotAnchor(ObjectHandle, Record.Request.Anchor)
  self:ApplyPlotActorOrientation(ObjectHandle, Record)
  local Actor = ObjectHandle:GetInteractingObjectActor()
  if nil ~= Actor and Actor:IsValid() and Actor:IsA(UE.ASPHomeDecorationSoftActor.StaticClass()) and nil ~= ConfigSnapshot then
    Actor.SoftConfigID = tonumber(ConfigSnapshot.SourceConfigID) or 0
  end
  if nil ~= Actor and Actor:IsValid() and nil ~= Actor.RevealAfterPlacement then
    Actor:RevealAfterPlacement()
  end
  Record.ObjectHandle = nil
  Record.ObjectHandleInstanceID = nil
  local DecorationHandle = lt_HD_SoftDecoration_Instance:New(self.ObjectLoader, InteractingObjectInstanceID, ObjectHandle, ConfigSnapshot)
  self:CompleteRequest(Record, DecorationHandle, true)
end

function lt_HD_SoftDecorationSpawner:ApplyPlotActorOrientation(ObjectHandle, Record)
  local RequestTransform = Record and Record.Request and Record.Request.Transform or nil
  if nil == ObjectHandle or nil == RequestTransform then
    return false
  end
  local Actor = ObjectHandle:GetInteractingObjectActor()
  if not (nil ~= Actor and Actor:IsValid()) or not Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return false
  end
  if nil == Actor.SetPlotActorTransform then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>ApplyPlotActorOrientation  SetPlotActorTransform unavailable, InstanceID=%s", tostring(ObjectHandle.InteractingObjectInstanceID)))
    return false
  end
  local _, Rotation = UE.UKismetMathLibrary.BreakTransform(RequestTransform)
  local AppliedHostRotation = UE.FRotator(Rotation.Pitch, Rotation.Yaw + 90.0, Rotation.Roll)
  Actor:K2_SetActorRotation(AppliedHostRotation, true)
  Actor:SetPlotActorTransform(Actor:GetTransform())
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>ApplyPlotActorOrientation  applied, InstanceID=%s, EntryID=%s, SlotYaw=%s, HostYaw=%s", tostring(ObjectHandle.InteractingObjectInstanceID), tostring(Record.Request.EntryID), tostring(Rotation.Yaw), tostring(AppliedHostRotation.Yaw)))
  return true
end

function lt_HD_SoftDecorationSpawner:AlignObjectToSlotAnchor(ObjectHandle, Anchor)
  local Actor = ObjectHandle:GetInteractingObjectActor()
  if nil == Actor then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>AlignObjectToSlotAnchor, actor not ready, skip align, InstanceID=%s", tostring(ObjectHandle.InteractingObjectInstanceID)))
    return
  end
  Anchor = Anchor or {}
  local AnchorConfig = UE.FSPHomeDecorationAnchor()
  AnchorConfig.X = Anchor.X or 1
  AnchorConfig.Y = Anchor.Y or 1
  AnchorConfig.Z = Anchor.Z or 2
  UE.USPHomeDecorationFunctionLibrary.AlignDecorationActorToSlotAnchor(Actor, AnchorConfig)
end

function lt_HD_SoftDecorationSpawner:ReleaseRecordLoadingHandle(Record)
  local LoadingHandle = Record.LoadingHandle
  Record.LoadingHandle = nil
  if nil == LoadingHandle then
    return
  end
  local ObjectLoader = self.ObjectLoader
  if nil ~= ObjectLoader then
    for Index = #(ObjectLoader.PendingLoadQueue or {}), 1, -1 do
      if ObjectLoader.PendingLoadQueue[Index] == LoadingHandle then
        table.remove(ObjectLoader.PendingLoadQueue, Index)
      end
    end
    local EntryID = Record.Request.EntryID
    if nil ~= ObjectLoader.LoadingHandleList and ObjectLoader.LoadingHandleList[EntryID] == LoadingHandle then
      ObjectLoader.LoadingHandleList[EntryID] = nil
    end
  end
  LoadingHandle:OnUnInitialize()
end

function lt_HD_SoftDecorationSpawner:Destroy()
  if self.bDestroyed then
    return
  end
  self.bDestroyed = true
  local RequestIDs = {}
  for RequestID in pairs(self.ActiveRequests) do
    table.insert(RequestIDs, RequestID)
  end
  for _, RequestID in ipairs(RequestIDs) do
    self:CancelRequest(RequestID)
  end
  self.ActiveRequests = {}
end

function lt_HD_SoftDecorationSpawner:CancelRequest(RequestID)
  local Record = self.ActiveRequests[RequestID]
  if nil == Record then
    return false
  end
  self.ActiveRequests[RequestID] = nil
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecorationSpawner=>CancelRequest, EntryID=%s, SlotID=%s, DecorationItemID=%s, RequestID=%s, Stage=%s", tostring(Record.Request.EntryID), tostring(Record.Request.Context and Record.Request.Context.SlotID), tostring(Record.Request.DecorationItemID), tostring(RequestID), tostring(Record.Stage)))
  if Record.Stage == RequestStage.Creating and nil ~= Record.ObjectHandle then
    local ObjectHandle = Record.ObjectHandle
    if ObjectHandle.InteractingObjectInstanceID == Record.ObjectHandleInstanceID then
      ObjectHandle.Delegate_OnInteractingObjectReady:UnBind()
      ObjectHandle:DestroyInteractingObject()
    end
    Record.ObjectHandle = nil
    Record.ObjectHandleInstanceID = nil
  end
  self:ReleaseRecordLoadingHandle(Record)
  return true
end

function lt_HD_SoftDecorationSpawner:CompleteRequest(Record, DecorationHandle, bSuccess)
  self.ActiveRequests[Record.RequestID] = nil
  self:ReleaseRecordLoadingHandle(Record)
  Record.Callback(Record.CallbackOwner, Record.Request.Context, Record.Request.DecorationItemID, DecorationHandle, bSuccess)
end

return lt_HD_SoftDecorationSpawner
