local SM_Common_SceneWidgetManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_SceneWidgetManager.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SceneWidgetManager/SMC_Common_SceneWidgetManager"):New()
SM_Common_SceneWidgetManager.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SceneWidgetManager/SL_Common_SceneWidgetManager"):New()

function SM_Common_SceneWidgetManager:OnInitialize(MainModuleConfig)
  local CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
  if nil == CPPUIManager then
    _SP.Logger.LogWarn(string.format("UIManager:Initialize CPPUIManager is nil"))
  end
  self.CPPUIManager = CPPUIManager
  self.AudioIdTab = {
    14271,
    14271,
    14273,
    14272,
    14274,
    14036
  }
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.AudioIdTab)
end

function SM_Common_SceneWidgetManager:StartLoadAsset(MainModuleConfig, SubModulePath, WaitingList)
  local CurveTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SceneWidgetCurveTable)
  self.SceneWidgetCurveLoadTable = {}
  self.CurveLoadingHandleTbl = {}
  for k, v in pairs(CurveTable) do
    local DelegateID = _SP.LoadManager:AsyncLoadAsset(v.CurvePath, self, self.OnSceneWidgetCurveLoadOver, {
      v.ID
    }, "UIManager")
    self.SceneWidgetCurveLoadTable[DelegateID] = v.ID
    self.CurveLoadingHandleTbl[DelegateID] = v.ID
  end
  self.LoadingHandle = WaitingList:RegisterWaitingList(self.SubModulePath .. "LoadingCurve")
end

function SM_Common_SceneWidgetManager:OnSceneWidgetCurveLoadOver(DelegateID, Curve, ID, ErrorCode)
  ID = ID or self.SceneWidgetCurveLoadTable[DelegateID]
  self.SceneWidgetCurveLoadTable[DelegateID] = nil
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("SM_Common_SceneWidgetManager:OnSceneWidgetCurveLoadOver load failed, DelegateID=%s, ID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ID), tostring(ErrorCode))
  elseif nil ~= Curve then
    _SP.UIManager.UIManager.SceneWidgetManager:RegisterSceneWidgetCurve(ID, Curve)
  else
    _SP.Logger.LogError("SM_Common_SceneWidgetManager:OnSceneWidgetCurveLoadOver Curve is nil, DelegateID=%s, ID=%s", tostring(DelegateID), tostring(ID))
  end
  if _SP.CountOfTableValue(self.SceneWidgetCurveLoadTable) <= 0 and nil ~= self.LoadingHandle then
    self.LoadingHandle:OnWaitingOver()
  end
end

function SM_Common_SceneWidgetManager:OnUnInitialize()
  for k, v in pairs(self.CurveLoadingHandleTbl) do
    _SP.UIManager.UIManager.SceneWidgetManager:UnRegisterSceneWidgetCurve(v)
    _SP.LoadManager:ReleaseLoadHandle(k)
  end
  self.CurveLoadingHandleTbl = {}
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.AudioIdTab)
end

function SM_Common_SceneWidgetManager:NeedAutoTickSystem()
  return true
end

function SM_Common_SceneWidgetManager:ToggleAllVisibleSceneWidgetVisibility()
  local SceneWidgetCreateSystem = self:GetSubModuleSystem("SceneWidgetCreateSystem")
  if SceneWidgetCreateSystem then
    SceneWidgetCreateSystem:ToggleAllVisibleSceneWidgetVisibility()
  end
end

function SM_Common_SceneWidgetManager:RestoreCachedSceneComponentVisibleState()
  local SceneWidgetCreateSystem = self:GetSubModuleSystem("SceneWidgetCreateSystem")
  if SceneWidgetCreateSystem then
    SceneWidgetCreateSystem:RestoreCachedSceneComponentVisibleState()
  end
end

function SM_Common_SceneWidgetManager:UpdateNPCIconWidgetVisibility(SceneWidgetComponentID, bVisible)
  local NpcIconWidgetSystem = self:GetSubModuleSystem("NPCIconWidgetSystem")
  if NpcIconWidgetSystem then
    local Controller = NpcIconWidgetSystem:GetWidgetController(SceneWidgetComponentID)
    if Controller and Controller.SetRootWidgetVisible then
      _SP.UIManager:UILog("SM_Common_SceneWidgetManager:UpdateNPCIconWidgetVisibility SceneWidgetComponentID : %s , bVisible : %s", tostring(SceneWidgetComponentID), tostring(bVisible))
      Controller:SetRootWidgetVisible(bVisible)
    else
      _SP.UIManager:UILog("SM_Common_SceneWidgetManager:MarkWidgetPendingVisible SceneWidgetComponentID : %s , bVisible : %s , Controller is nil", tostring(SceneWidgetComponentID), tostring(bVisible))
      NpcIconWidgetSystem:MarkWidgetPendingVisible(SceneWidgetComponentID, bVisible)
    end
  end
end

function SM_Common_SceneWidgetManager:CreateSceneWidget(InSceneWidgetType, InFunctionConsumerType, InConsumerID)
  _SP.UIManager:UILog("SM_Common_SceneWidgetManager:CreateSceneWidget InSceneWidgetType : %s , InFunctionConsumerType : %s , InConsumerID : %s", tostring(InSceneWidgetType), tostring(InFunctionConsumerType), tostring(InConsumerID))
  return _SP.UIManager:RequestSceneWidgetAssemble(InSceneWidgetType, InFunctionConsumerType, InConsumerID)
end

function SM_Common_SceneWidgetManager:RequestDestroySceneWidget(SceneWidgetComponentID)
  return self.SubSystems.SceneWidgetCreateSystem:RequestDestroySceneWidget(SceneWidgetComponentID)
end

function SM_Common_SceneWidgetManager:SetSceneWidgetSize(SceneWidgetComponentID, InSizeX, InSizeY)
  self.CPPUIManager.SceneWidgetManager:SetSceneComponentWidgetSizeBySceneWidgetID(SceneWidgetComponentID, _SP.TypeConversion.toUEVector2D(_SP.BaseType.FVector2D:new(InSizeX, InSizeY)))
end

function SM_Common_SceneWidgetManager:SetSceneWidgetLocation(SceneWidgetComponentID, InLocationX, InLocationY, InLocationZ)
  self.CPPUIManager.SceneWidgetManager:SetSceneComponentLocationBySceneWidgetID(SceneWidgetComponentID, _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(InLocationX, InLocationY, InLocationZ)))
end

function SM_Common_SceneWidgetManager:UpdateSceneWidgetAttachSocketAndRelativeLocation(SceneWidgetComponentID, AttachSocketName, RelativeLocation, CapsuleHeightOffset)
  self.CPPUIManager.SceneWidgetManager:UpdateSceneWidgetAttachSocketAndRelativeLocation(SceneWidgetComponentID, AttachSocketName, RelativeLocation, CapsuleHeightOffset)
end

function SM_Common_SceneWidgetManager:UpdateSceneWidgetVisibility(SceneWidgetComponentID, bNewVisibility)
  self.CPPUIManager.SceneWidgetManager:UpdateSceneWidgetVisibility(SceneWidgetComponentID, bNewVisibility)
end

function SM_Common_SceneWidgetManager:IsSceneWidgetComponentVisible(SceneWidgetComponentID)
  return self.CPPUIManager.SceneWidgetManager:IsSceneWidgetComponentVisible(SceneWidgetComponentID)
end

function SM_Common_SceneWidgetManager:TryToggleSceneWidgetVisibilityBySceneWidgetID(SceneWidgetComponentID, bTargetVisibleState, bPropagateToChildren)
  return self.CPPUIManager.SceneWidgetManager:TryToggleSceneWidgetVisibilityBySceneWidgetID(SceneWidgetComponentID, bTargetVisibleState, bPropagateToChildren)
end

function SM_Common_SceneWidgetManager:UpdateSceneWidgetScale(SceneWidgetComponentID, Scale)
  self.CPPUIManager.SceneWidgetManager:UpdateSceneWidgetScale(SceneWidgetComponentID, Scale)
end

function SM_Common_SceneWidgetManager:UpdateSceneWidgetActorScale(SceneWidgetComponentID, Scale)
  self.CPPUIManager.SceneWidgetManager:UpdateSceneWidgetActorScale(SceneWidgetComponentID, Scale)
end

function SM_Common_SceneWidgetManager:UpdateSceneWidgetDrawSizeByScale(SceneWidgetComponentID, Vector2DScale)
  self.CPPUIManager.SceneWidgetManager:UpdateSceneWidgetDrawSizeByScale(SceneWidgetComponentID, Vector2DScale)
end

function SM_Common_SceneWidgetManager:CreateSceneWidgetWithActor(World, WidgetType, WidgetTransform)
  return self.CPPUIManager.SceneWidgetManager:RequestSceneWidgetWithActor(World, WidgetType, WidgetTransform)
end

function SM_Common_SceneWidgetManager:CreateScenarioTextSceneWidgetWithActor(WidgetTransform)
  return self:CreateSceneWidgetWithActor(_SP.GetWorld(), _SP.DataManager.DataEnumTypeConfig.SceneWidgetType.ScenarioCommon, WidgetTransform)
end

return SM_Common_SceneWidgetManager
