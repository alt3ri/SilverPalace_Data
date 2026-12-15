local lt_common_DestructableObject_Instance = {}

function lt_common_DestructableObject_Instance:OnConstruct(ID, InstanceData)
  self.InstanceID = ID
  self.InstanceData = InstanceData
  self.ParentSubModule = nil
  self.DOManager = nil
  self.DOInstanceRotationUE = _SP.TypeConversion.toUERotator(self.InstanceData.Rotation)
  self.DOInstanceLocationUE = _SP.TypeConversion.toUEVector(self.InstanceData.Location)
end

function lt_common_DestructableObject_Instance:OnInteractingObjectLoadOver(InteractingObjectID)
  if self.InteractingObjects == nil then
    return
  end
  local InteractingObject = self.InteractingObjects[InteractingObjectID]
  if nil ~= InteractingObject then
    InteractingObject.LoadingHandle.OnLoadingOver:UnBind()
    InteractingObject.LoadingOver = true
    InteractingObject.ObjectHandle = InteractingObject.LoadingHandle:CreateLoadedInteractingObject(InteractingObject.ObjectTransformUE, 0, false)
    InteractingObject.ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, InteractingObjectID)
  end
end

return lt_common_DestructableObject_Instance
