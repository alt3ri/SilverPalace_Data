local s_CSM_CI_ObjectLightSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CI_ObjectLightSystem:OnConstruct(waitingList)
  local SubModuleConfig = self.SubModuleConfig
  self.ObjectLightObjectID = SubModuleConfig.ObjectLightObjectID
  self.ObjectLightModuleName = SubModuleConfig.ObjectLightModuleName
  self.ObjectLightStartState = SubModuleConfig.ObjectLightStartState
  self.ObjectLightLogicEventKey = SubModuleConfig.ObjectLightLogicEventKey
  self.ObjectLightConfigSheetPrefix = SubModuleConfig.ObjectLightConfigSheetPrefix
  self.ObjectLightConfigKey = SubModuleConfig.ObjectLightConfigKey
  self.Instance = nil
  self.LoadingHandle = nil
  self.ObjectHandle = nil
  self.bSessionActive = false
  self.bLightOn = false
end

function s_CSM_CI_ObjectLightSystem:OnInitialize(waitingList)
  self.ObjectLightSystemUE = _SP.GetSPGameSystem(UE.USPCaseInspectObjectLightSystem.StaticClass())
  if self.ObjectLightSystemUE == nil then
    _SP.Logger.LogWarn("[CIS][OL]:USPCaseInspectObjectLightSystem is nil")
    return
  end
  local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if nil == InteractingObjectSubModule then
    _SP.Logger.LogWarn("[CIS][OL]:InteractingObjectSubModule is nil")
    return
  end
  self.InteractingObjectLoaderSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  if nil == self.InteractingObjectLoaderSystem then
    _SP.Logger.LogWarn("[CIS][OL]:ObjectLoaderSystem is nil")
    return
  end
end

function s_CSM_CI_ObjectLightSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CI_ObjectLightSystem:OnActive()
end

function s_CSM_CI_ObjectLightSystem:OnClear(waitingList)
  self:EndInspectInstance(self.Instance)
end

function s_CSM_CI_ObjectLightSystem:OnUnInitialize()
  self:EndInspectInstance(self.Instance)
  self.ObjectLightSystemUE = nil
end

function s_CSM_CI_ObjectLightSystem:GetInstanceContext()
  local Instance = self.Instance
  if nil == Instance or nil == Instance.TemplateData then
    return "CI=nil Layer=nil"
  end
  return string.format("CI=%s Layer=%s", tostring(Instance.TemplateData.ID), tostring(Instance.CurrentLayer))
end

function s_CSM_CI_ObjectLightSystem:BeginInspectInstance(Instance)
  if nil == Instance then
    return
  end
  self:EndInspectInstance(self.Instance)
  self.Instance = Instance
  self.bSessionActive = true
  self.bLightOn = false
  self:ReadObjectLightParams(Instance)
  _SP.Logger.Log(string.format("[CIS][OL]:begin inspect instance %s Outer=%s Inner=%s Intensity=%s Radius=%s", self:GetInstanceContext(), tostring(self.OuterConeAngle), tostring(self.InnerConeAngle), tostring(self.Intensity), tostring(self.AttenuationRadius)))
  self:RequestCreateLightObject()
end

function s_CSM_CI_ObjectLightSystem:EndInspectInstance(Instance)
  if self.bSessionActive ~= true and self.Instance == nil then
    return
  end
  _SP.Logger.Log(string.format("[CIS][OL]:end inspect instance %s LightOn=%s", self:GetInstanceContext(), tostring(self.bLightOn)))
  self.bSessionActive = false
  self.bLightOn = false
  if nil ~= self.LoadingHandle then
    self.LoadingHandle.OnLoadingOver:UnBind()
    self.LoadingHandle:Cancel()
    self.LoadingHandle:OnUnInitialize()
    self.LoadingHandle = nil
  end
  if nil ~= self.ObjectHandle then
    self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.ObjectHandle:DestroyInteractingObject()
    self.ObjectHandle = nil
  end
  if nil ~= self.ObjectLightSystemUE then
    self.ObjectLightSystemUE:SetLightActor(nil)
  end
  self.Instance = nil
end

function s_CSM_CI_ObjectLightSystem:RequestCreateLightObject()
  if self.bSessionActive ~= true then
    return
  end
  local LoadingHandle = self.InteractingObjectLoaderSystem:LoadInteractingObject(self.ObjectLightObjectID, self.ObjectLightModuleName)
  if nil == LoadingHandle then
    return
  end
  LoadingHandle.OnLoadingOver:Bind(self, self.OnLightObjectLoadOver)
  self.LoadingHandle = LoadingHandle
  _SP.Logger.Log(string.format("[CIS][OL]:request create light object %s ObjectID=%s Module=%s", self:GetInstanceContext(), tostring(self.ObjectLightObjectID), tostring(self.ObjectLightModuleName)))
end

function s_CSM_CI_ObjectLightSystem:OnLightObjectLoadOver(InteractingObjectID)
  if self.bSessionActive ~= true or self.LoadingHandle == nil then
    return
  end
  self.LoadingHandle.OnLoadingOver:UnBind()
  self:CreateLightObject()
end

function s_CSM_CI_ObjectLightSystem:CreateLightObject()
  local LoadingHandle = self.LoadingHandle
  if nil == LoadingHandle then
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
  local ObjectHandle = LoadingHandle:CreateLoadedInteractingObject(Transform, self.ObjectLightStartState, true)
  if nil == ObjectHandle then
    return
  end
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnLightObjectCreateOver)
  self.ObjectHandle = ObjectHandle
end

function s_CSM_CI_ObjectLightSystem:OnLightObjectCreateOver(InstanceID)
  if self.bSessionActive ~= true or self.ObjectHandle == nil then
    return
  end
  self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  local Actor = self.ObjectHandle:GetInteractingObjectActor()
  if nil == Actor then
    return
  end
  if nil == self.ObjectLightSystemUE then
    return
  end
  self.ObjectLightSystemUE:SetLightActor(Actor)
  if true ~= self.ObjectLightSystemUE:SetLightParams(self.OuterConeAngle, self.InnerConeAngle, self.Intensity, self.AttenuationRadius) then
    _SP.Logger.LogError(string.format("[CIS][OL]:set light params rejected %s Outer=%s Inner=%s Intensity=%s Radius=%s", self:GetInstanceContext(), tostring(self.OuterConeAngle), tostring(self.InnerConeAngle), tostring(self.Intensity), tostring(self.AttenuationRadius)))
  end
  _SP.Logger.Log(string.format("[CIS][OL]:light object created %s", self:GetInstanceContext()))
end

function s_CSM_CI_ObjectLightSystem:ReadObjectLightParams(Instance)
  local KeyConfig = self.ObjectLightConfigKey
  local CaseInspectID = Instance.TemplateData and Instance.TemplateData.ID
  local SheetName = self.ObjectLightConfigSheetPrefix .. tostring(CaseInspectID)
  local Context = string.format("CI=%s Sheet=%s", tostring(CaseInspectID), tostring(SheetName))
  local ParagraphValueMap = {}
  local Sheet = _SP.DataManager:GetTable(SheetName)
  if nil == Sheet then
    _SP.Logger.LogError(string.format("[CIS][OL]s:read object light params failed TableMissing=%s", tostring(SheetName)))
  else
    for _, Row in pairs(Sheet) do
      if nil ~= Row.Key then
        ParagraphValueMap[Row.Key] = Row.Value
      end
    end
  end
  self.OuterConeAngle = ParagraphValueMap[KeyConfig.OuterConeAngle]
  self.InnerConeAngle = ParagraphValueMap[KeyConfig.InnerConeAngle]
  self.Intensity = ParagraphValueMap[KeyConfig.Intensity]
  self.AttenuationRadius = ParagraphValueMap[KeyConfig.AttenuationRadius]
  if self.InnerConeAngle > self.OuterConeAngle then
    _SP.Logger.LogError(string.format("[CIS][OL]:inner cone angle clamped %s Key=%s Inner=%s Outer=%s", Context, tostring(KeyConfig.InnerConeAngle), tostring(self.InnerConeAngle), tostring(self.OuterConeAngle)))
    self.InnerConeAngle = self.OuterConeAngle
  end
end

function s_CSM_CI_ObjectLightSystem:OpenLight()
  if self.bSessionActive ~= true then
    return false
  end
  if true == self.bLightOn then
    return true
  end
  if self.ObjectHandle == nil then
    return false
  end
  self.bLightOn = true
  self:SetLightPoseFromCamera()
  self.ObjectHandle:SendLogicEvent(self.ObjectLightLogicEventKey.OpenLight)
  _SP.Logger.Log(string.format("[CIS][OL]:open object light %s LogicEventKey=%s", self:GetInstanceContext(), tostring(self.ObjectLightLogicEventKey.OpenLight)))
  return true
end

function s_CSM_CI_ObjectLightSystem:CloseLight()
  if self.bSessionActive ~= true then
    return false
  end
  if true ~= self.bLightOn then
    return true
  end
  self.bLightOn = false
  if self.ObjectHandle == nil then
    return true
  end
  self.ObjectHandle:SendLogicEvent(self.ObjectLightLogicEventKey.CloseLight)
  _SP.Logger.Log(string.format("[CIS][OL]:close object light %s LogicEventKey=%s", self:GetInstanceContext(), tostring(self.ObjectLightLogicEventKey.CloseLight)))
  return true
end

function s_CSM_CI_ObjectLightSystem:SetLightPoseFromCamera()
  if self.ObjectLightSystemUE == nil then
    return false
  end
  local X, Y, Z, Pitch, Yaw = _SP.CameraSystem:GetCameraLocationRotation()
  if nil == X or nil == Pitch then
    _SP.Logger.LogWarn(string.format("[CIS][OL]:set light pose failed %s Reason=CameraPoseMissing", self:GetInstanceContext()))
    return false
  end
  local Location = UE.FVector(X, Y, Z)
  local Direction = UE.UKismetMathLibrary.Conv_RotatorToVector(UE.FRotator(Pitch, Yaw, 0))
  local Rotation = UE.UKismetMathLibrary.Conv_VectorToRotator(Direction)
  return self.ObjectLightSystemUE:SetLightPose(Location, Rotation) == true
end

return s_CSM_CI_ObjectLightSystem
