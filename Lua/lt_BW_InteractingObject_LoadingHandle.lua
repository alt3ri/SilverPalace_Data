local lt_BW_InteractingObject_LoadingHandle = {}
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingObject_LoadingHandle:OnConstruct()
end

function lt_BW_InteractingObject_LoadingHandle:InitLoadInfo(StateLoaderPath, ActorLoadPath, InteractingObjectTemplateID, InteractingTypeID, ObjectLoaderSystem, HeavyType, ModuleName)
  self.OnLoadingOver = _SP.DeclarationUtil.LuaDelegate()
  self.OnLoadingFailed = _SP.DeclarationUtil.LuaDelegate()
  self.bIsStateLoadingOver = false
  self.bIsActorLoadingOver = false
  self.InteractingObjectTemplateID = InteractingObjectTemplateID
  self.InteractingTypeID = InteractingTypeID
  self.ObjectLoaderSystem = ObjectLoaderSystem
  self.InteractingObjectStartState = 0
  self.bHaveProcessed = false
  self.ModuleName = ModuleName or "Unknown"
  self.HeavyType = HeavyType
  self.StateLoaderBPPath = StateLoaderPath
  self.ActorLoadBPPath = ActorLoadPath
end

function lt_BW_InteractingObject_LoadingHandle:RequestAsyncLoadAsset()
  local loadTag = {
    self.ModuleName,
    "+",
    "InteractingObject"
  }
  local loadTagStr = table.concat(loadTag)
  self.LoadHandle_StateLoader = _SP.LoadManager:AsyncLoadAsset(self.StateLoaderBPPath, self, self.OnLoadFinish_StateLoadPath, {}, loadTagStr)
  self.LoadHandle_ActorLoader = _SP.LoadManager:AsyncLoadAsset(self.ActorLoadBPPath, self, self.OnLoadFinish_ActorLoadPath, {}, loadTagStr)
end

function lt_BW_InteractingObject_LoadingHandle:OnUnInitialize()
  self.OnLoadingOver:UnBind()
  self.OnLoadingFailed:UnBind()
  if self.DelegateHandle_SequenceActorLoaded then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DelegateHandle_SequenceActorLoaded)
    self.DelegateHandle_SequenceActorLoaded = nil
  end
  self.SequenceIDList = nil
  self:ReleaseLoadHandlers()
end

function lt_BW_InteractingObject_LoadingHandle:ReleaseLoadHandlers()
  if self.LoadHandle_StateLoader then
    _SP.LoadManager:ReleaseLoadHandle(self.LoadHandle_StateLoader)
    self.LoadHandle_StateLoader = nil
  end
  if self.LoadHandle_ActorLoader then
    _SP.LoadManager:ReleaseLoadHandle(self.LoadHandle_ActorLoader)
    self.LoadHandle_ActorLoader = nil
  end
end

function lt_BW_InteractingObject_LoadingHandle:CreateLoadedInteractingObject(Transform, StartState, bAutoActive, PlotActorID)
  if self:GetIsLoadingFinish() then
    if nil == bAutoActive then
      bAutoActive = true
    end
    return self.ObjectLoaderSystem:CreateInteractingObject(self.InteractingObjectTemplateID, Transform, self, StartState, bAutoActive, self.HeavyType, self.ModuleName, PlotActorID)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_LoadingHandle:CreateLoadedInteractingObject GetIsLoadingFinish is false")
  end
  return nil
end

function lt_BW_InteractingObject_LoadingHandle:OnLoadFinish_StateLoadPath(DelegateID, LoadedObject, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("lt_BW_InteractingObject_LoadingHandle:OnLoadFinish_StateLoadPath load failed, InteractingObjectTemplateID : %s , ErrorCode : %s", tostring(self.InteractingObjectTemplateID), tostring(ErrorCode))
  end
  if nil ~= LoadedObject then
    self.bIsStateLoadingOver = true
    self.LoadedObject_State = LoadedObject
    self:CheckLoadFinish()
  else
    _SP.Logger.LogError("lt_BW_InteractingObject_LoadingHandle:OnLoadFinish_StateLoadPath InteractingObjectTemplateID : %s , LoadedObject Is nil", tostring(self.InteractingObjectTemplateID))
  end
end

function lt_BW_InteractingObject_LoadingHandle:OnLoadFinish_ActorLoadPath(DelegateID, LoadedObject, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("lt_BW_InteractingObject_LoadingHandle:OnLoadFinish_ActorLoadPath load failed, ID : %s , ErrorCode : %s", tostring(self.InteractingTypeID), tostring(ErrorCode))
  end
  if nil ~= LoadedObject then
    if LoadedObject:GetDefaultObject():IsA(UE.AInteractingPlotActor.StaticClass()) then
      local PlotActorID = self.PlotActorID or LoadedObject:GetDefaultObject().PlotActorID
      self.PlotActorID = PlotActorID
      self.LoadedObject_Actor = LoadedObject
      local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
      if nil ~= InteractingObjectManager then
        if self.FaceToPlayer == true then
          InteractingObjectManager:SetPlotFaceToPlayer(LoadedObject)
        end
        if self.PlotActionName then
          for _, ActionName in ipairs(self.PlotActionName) do
            InteractingObjectManager:AddActionToPlotActor(ActionName, LoadedObject)
          end
        end
        self.PlotActionName = nil
        InteractingObjectManager:StartLoadPlotActor(LoadedObject, PlotActorID, self.ModuleName, self.InteractingObjectTemplateID)
        self.DelegateHandle_PlotActorLoaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractingObjectPlotLoaded, self, self.OnPlotLoaded)
      end
    elseif LoadedObject:GetDefaultObject():IsA(UE.AInteractingLevelSequenceActor.StaticClass()) then
      local SequenceIDList = LoadedObject:GetDefaultObject().SequenceIDList
      self.SequenceIDList = {}
      for i, v in pairs(SequenceIDList) do
        self.SequenceIDList[v] = false
      end
      self.LoadedObject_Actor = LoadedObject
      local InteractingObjectManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractingObjectManager.StaticClass())
      if nil ~= InteractingObjectManager then
        InteractingObjectManager:StartLoadSequence(LoadedObject)
        self.DelegateHandle_SequenceActorLoaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractingSequenceLoaded, self, self.OnSequenceLoaded)
      end
    else
      self.bIsActorLoadingOver = true
      self.LoadedObject_Actor = LoadedObject
      self:CheckLoadFinish()
    end
  else
    _SP.Logger.LogWarn("lt_BW_InteractingObject_LoadingHandle:OnLoadFinish_ActorLoadPath ID : %s , LoadedObject Is nil", tostring(self.InteractingObjectTemplateID))
  end
end

function lt_BW_InteractingObject_LoadingHandle:NeedAddActionToPlotActor(NewPlotActorName)
  if not self.PlotActionName then
    self.PlotActionName = {}
  end
  self.PlotActionName[#self.PlotActionName + 1] = NewPlotActorName
end

function lt_BW_InteractingObject_LoadingHandle:SetPlotFaceToPlayer()
  self.FaceToPlayer = true
end

function lt_BW_InteractingObject_LoadingHandle:OnPlotLoaded(PlotActorID)
  if PlotActorID == self.PlotActorID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DelegateHandle_PlotActorLoaded)
    self.bIsActorLoadingOver = true
    self:CheckLoadFinish()
  end
end

function lt_BW_InteractingObject_LoadingHandle:OnSequenceLoaded(SequenceID)
  self.SequenceIDList[SequenceID] = true
  for k, v in pairs(self.SequenceIDList) do
    if false == v then
      return
    end
  end
  self.SequenceIDList = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.DelegateHandle_SequenceActorLoaded)
  self.bIsActorLoadingOver = true
  self:CheckLoadFinish()
end

function lt_BW_InteractingObject_LoadingHandle:CheckLoadFinish()
  if self.bIsStateLoadingOver == true and true == self.bIsActorLoadingOver then
    self:OnFinishLoading()
  end
end

function lt_BW_InteractingObject_LoadingHandle:GetIsLoadingFinish()
  if self.bIsActorLoadingOver == true and true == self.bIsStateLoadingOver then
    return true
  end
  return false
end

function lt_BW_InteractingObject_LoadingHandle:OnFinishLoading()
  if self.bHaveProcessed == true then
    return
  end
  self.OnLoadingOver:ExecuteIfBind(self.InteractingObjectTemplateID)
  self.bHaveProcessed = true
end

function lt_BW_InteractingObject_LoadingHandle:Cancel()
  self.OnLoadingOver:UnBind()
  self.OnLoadingFailed:UnBind()
end

function lt_BW_InteractingObject_LoadingHandle:OnFailedToLoading()
  self.OnLoadingFailed:ExecuteIfBind(self.InteractingObjectTemplateID)
end

return lt_BW_InteractingObject_LoadingHandle
