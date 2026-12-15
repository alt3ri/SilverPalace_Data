local c_UMG_Scenario_DynamicControllerBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_DynamicControllerBase:OnInitialize()
end

function c_UMG_Scenario_DynamicControllerBase:OnUnInitialize()
  self:SetScenarioUILayout(nil)
  self:DestroyAll3DUI()
  self.bScenarioWidgetWasAttachedIn3D = nil
end

function c_UMG_Scenario_DynamicControllerBase:OnShow()
end

function c_UMG_Scenario_DynamicControllerBase:OpenScenarioWidget(OpenData)
  local bIs3DUI = OpenData and OpenData.bIs3DUI or false
  self.SafeRectWarnedTags = nil
  self.ScenarioUILayoutClosing = false
  self.bScenarioUILayout3DUI = bIs3DUI
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Unregister(self, true)
  end
  local UIInstanceID = self:InternalProcess3DUI(OpenData)
  return self:FinishScenarioWidgetOpen(self:OnOpenScenarioWidget(OpenData, UIInstanceID))
end

function c_UMG_Scenario_DynamicControllerBase:PrepareScenarioWidgetOpen(bIs3DUI)
  if self.Active3DUIInstanceID and self.bIsShow then
    self:OnHide_ControllerBase()
  end
  self:DestroyAll3DUI()
  if not bIs3DUI and self.bScenarioWidgetWasAttachedIn3D then
    self.bScenarioWidgetWasAttachedIn3D = nil
    local WidgetInfo = self.WidgetInfo
    if WidgetInfo and WidgetInfo.WindowLayer and WidgetInfo.WindowLayer > 0 then
      _SP.UIManager.UIManager:AddWidgetToLayer(WidgetInfo.WindowLayer, self.ControllerID, WidgetInfo.ZOrder)
    end
  end
end

function c_UMG_Scenario_DynamicControllerBase:FinishScenarioWidgetOpen(...)
  if self.ScenarioUILayout then
    if self.bScenarioUILayout3DUI then
      self:_WarnSafeRectOnce(self:GetSafeRectLogTag(), "A2D layout does not move a scene widget")
    else
      local Definition = self:GetScenarioUILayoutDefinition()
      if Definition then
        self.ScenarioUILayout:Register(self, Definition)
      elseif false ~= Definition then
        self:_WarnSafeRectOnce(self:GetSafeRectLogTag(), "A2D screen content is not declared; asset coverage is required")
      end
    end
  end
  return ...
end

function c_UMG_Scenario_DynamicControllerBase:SetScenarioUILayout(Layout)
  if self.ScenarioUILayout ~= Layout then
    if self.ScenarioUILayout then
      self.ScenarioUILayout:Unregister(self, true)
    end
    self.ScenarioUILayout = Layout
    if not Layout then
      self.ScenarioUILayoutClosing = nil
    end
  end
end

function c_UMG_Scenario_DynamicControllerBase:GetScenarioUILayoutDefinition()
  return nil
end

function c_UMG_Scenario_DynamicControllerBase:PrepareScenarioUILayoutUpdate()
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Restore(self)
  end
end

function c_UMG_Scenario_DynamicControllerBase:RequestScenarioUILayout()
  if self.ScenarioUILayout then
    self.ScenarioUILayout:MarkDirty(self)
  end
end

function c_UMG_Scenario_DynamicControllerBase:InternalProcess3DUI(OpenData)
  local bIs3DUI = OpenData and OpenData.bIs3DUI
  local OpenedInstanceID
  if bIs3DUI then
    _SP.Logger.Log(string.format("c_UMG_Scenario_DynamicControllerBase:InternalProcess3DUI - ControllerID=%s, WidgetName=%s, bIs3DUI=%s", tostring(self.ControllerID), tostring(self.WidgetName), tostring(bIs3DUI)))
    local ActorLocation, ActorRotator
    local LocationX = tonumber(OpenData.LocationX) or 0
    local LocationY = tonumber(OpenData.LocationY) or 0
    local LocationZ = tonumber(OpenData.LocationZ) or 0
    if LocationX and LocationY and LocationZ then
      ActorLocation = _SP.BaseType.FVector:new(LocationX, LocationY, LocationZ)
    end
    local RotatorPitch = tonumber(OpenData.RotatorPitch) or 0
    local RotatorYaw = tonumber(OpenData.RotatorYaw) or 0
    local RotatorRoll = tonumber(OpenData.RotatorRoll) or 0
    if RotatorPitch and RotatorYaw and RotatorRoll then
      ActorRotator = _SP.BaseType.FRotator:new(RotatorPitch, RotatorYaw, RotatorRoll)
    end
    local UIScaleX = tonumber(OpenData.UIScaleX)
    local UIScaleY = tonumber(OpenData.UIScaleY)
    local UIScaleZ = tonumber(OpenData.UIScaleZ)
    local UIScale = _SP.BaseType.FVector:new(1, 1, 1)
    if UIScaleX and UIScaleY and UIScaleZ then
      UIScale.x = UIScaleX
      UIScale.y = UIScaleY
      UIScale.z = UIScaleZ
    end
    local SceneWidgetManager = self:GetOtherSubModule("SceneWidgetManager")
    if SceneWidgetManager and ActorLocation and ActorRotator then
      local WidgetTransform = _SP.TypeConversion.NewTransform(ActorLocation, ActorRotator)
      WidgetTransform = OpenData.ClapperTransform and WidgetTransform * OpenData.ClapperTransform or WidgetTransform
      local UIInstanceID = SceneWidgetManager:CreateScenarioTextSceneWidgetWithActor(WidgetTransform)
      if type(UIInstanceID) == "number" and UIInstanceID > 0 then
        local Instance = {
          SceneWidgetManager = SceneWidgetManager,
          ScenarioWidgetSystem = SceneWidgetManager:GetSubModuleSystem("ScenarioWidgetSystem")
        }
        self.Scenario3DUIInstances = self.Scenario3DUIInstances or {}
        self.Scenario3DUIInstances[UIInstanceID] = Instance
        self.Active3DUIInstanceID = UIInstanceID
        OpenedInstanceID = UIInstanceID
        if UIScale then
          SceneWidgetManager:UpdateSceneWidgetActorScale(UIInstanceID, _SP.TypeConversion.toUEVector(UIScale))
        end
        local ScenarioWidgetSystem = Instance.ScenarioWidgetSystem
        if ScenarioWidgetSystem then
          Instance.OnAddDelegateID = ScenarioWidgetSystem:RegisterOnAddToSceneWidgetDelegate(self, self._On3DUIAddToSceneWidgetDelegate)
          ScenarioWidgetSystem:AddChildToScenarioSceneWidget(UIInstanceID, self)
        end
      end
    end
    local Index = -1
    while true do
      Index = Index + 1
      local TextBlockName = OpenData["TextBlock_" .. Index]
      if not TextBlockName then
        break
      end
      if self.WidgetBP[TextBlockName] then
        local ShrinkWrapWidth = tonumber(OpenData["WrapWidth_" .. Index])
        local Justification = tonumber(OpenData["Justification_" .. Index])
        if ShrinkWrapWidth then
          self:SetWidgetLuaBindingValue(TextBlockName .. "_WrapTextAt", ShrinkWrapWidth)
          self:SetWidgetLuaBindingValue(TextBlockName .. "_ShrinkWrapWidth", ShrinkWrapWidth)
        end
        if Justification then
          self:SetWidgetLuaBindingValue(TextBlockName .. "_Justification", Justification)
        end
      end
    end
  end
  return OpenedInstanceID
end

function c_UMG_Scenario_DynamicControllerBase:Is3DUIAttached(UIInstanceID)
  local Instance = self.Scenario3DUIInstances and self.Scenario3DUIInstances[UIInstanceID]
  return nil ~= Instance and Instance.bAttached == true
end

function c_UMG_Scenario_DynamicControllerBase:Destroy3DUI(UIInstanceID)
  local Instances = self.Scenario3DUIInstances
  local Instance = Instances and Instances[UIInstanceID]
  if not Instance then
    return
  end
  Instances[UIInstanceID] = nil
  local bWasActive = self.Active3DUIInstanceID == UIInstanceID
  if bWasActive then
    self.Active3DUIInstanceID = nil
  end
  local ScenarioWidgetSystem = Instance.ScenarioWidgetSystem
  if ScenarioWidgetSystem then
    if Instance.OnAddDelegateID then
      ScenarioWidgetSystem:UnRegisterOnAddToSceneWidgetDelegate(Instance.OnAddDelegateID)
    end
    ScenarioWidgetSystem:CancelPendingAddToSceneWidget(UIInstanceID)
  end
  if bWasActive and Instance.bAttached and self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:RemoveFromParent()
  end
  Instance.SceneWidgetManager:RequestDestroySceneWidget(UIInstanceID)
end

function c_UMG_Scenario_DynamicControllerBase:DestroyAll3DUI()
  if self.Scenario3DUIInstances then
    for UIInstanceID in pairs(self.Scenario3DUIInstances) do
      self:Destroy3DUI(UIInstanceID)
    end
  end
end

function c_UMG_Scenario_DynamicControllerBase:_On3DUIAddToSceneWidgetDelegate(SceneComponentId)
  local Instance = self.Scenario3DUIInstances and self.Scenario3DUIInstances[SceneComponentId]
  if Instance and self.Active3DUIInstanceID == SceneComponentId and Instance.OnAddDelegateID then
    Instance.ScenarioWidgetSystem:UnRegisterOnAddToSceneWidgetDelegate(Instance.OnAddDelegateID)
    Instance.OnAddDelegateID = nil
    Instance.bAttached = true
    self.bScenarioWidgetWasAttachedIn3D = true
    self:OnShow_ControllerBase()
    _SP.Logger.Log(string.format("c_UMG_Scenario_DynamicControllerBase:_On3DUIAddToSceneWidgetDelegate - ControllerID=%s, SceneComponentId=%s", tostring(self.ControllerID), tostring(SceneComponentId)))
  end
end

function c_UMG_Scenario_DynamicControllerBase:CloseScenarioWidget()
  self:Destroy3DUI(self.Active3DUIInstanceID)
end

function c_UMG_Scenario_DynamicControllerBase:LoadResource(ResourceData)
end

function c_UMG_Scenario_DynamicControllerBase:UnLoadResource()
end

function c_UMG_Scenario_DynamicControllerBase:OnOpenScenarioWidget(Data)
end

function c_UMG_Scenario_DynamicControllerBase:OnHidden()
  if not self.ScenarioUILayoutClosing then
    self:SetScenarioUILayout(nil)
  end
end

function c_UMG_Scenario_DynamicControllerBase:GetSafeRectLogTag()
  return string.format("%s[%s]", tostring(self.WidgetName), tostring(self.ControllerID))
end

function c_UMG_Scenario_DynamicControllerBase:GetConfiguredSafeZoneMargin()
  if _SP.UIManager == nil or _SP.UIManager.UIManager == nil then
    return nil
  end
  local SafeZoneController = _SP.UIManager.UIManager.SafeZoneController
  if nil == SafeZoneController then
    return nil
  end
  local ModelName = SafeZoneController:GetCurrentModelName()
  if nil == ModelName or "" == ModelName then
    return nil
  end
  local bForce, ForceMargin = SafeZoneController:TryGetOverrideMargin_Force(ModelName)
  if bForce and nil ~= ForceMargin then
    return {
      Left = ForceMargin.Left,
      Top = ForceMargin.Top,
      Right = ForceMargin.Right,
      Bottom = ForceMargin.Bottom
    }
  end
  local bWeak, WeakMargin = SafeZoneController:TryGetOverrideMargin_Weak(ModelName)
  if bWeak and nil ~= WeakMargin then
    return {
      Left = WeakMargin.Left,
      Top = WeakMargin.Top,
      Right = WeakMargin.Right,
      Bottom = WeakMargin.Bottom
    }
  end
  local DefaultMargin = SafeZoneController.DefaultMargin
  if nil ~= DefaultMargin then
    return {
      Left = DefaultMargin.Left,
      Top = DefaultMargin.Top,
      Right = DefaultMargin.Right,
      Bottom = DefaultMargin.Bottom
    }
  end
  return nil
end

function c_UMG_Scenario_DynamicControllerBase:GetSafeRectViewportSize()
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  if nil == ViewportScale or ViewportScale <= 0 then
    return nil
  end
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / ViewportScale
  if nil == ViewportSize or ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
    return nil
  end
  return ViewportSize
end

function c_UMG_Scenario_DynamicControllerBase:GetScenarioEffectiveSafeRect(ViewportSize)
  if nil == ViewportSize then
    ViewportSize = self:GetSafeRectViewportSize()
  end
  if nil == ViewportSize then
    return UE.FVector2D(0, 0), UE.FVector2D(0, 0), false, false
  end
  local ParentSubModule = self.ParentSubModule
  if nil == ParentSubModule or nil == ParentSubModule.SafeRect then
    return UE.FVector2D(0, 0), UE.FVector2D(0, 0), false, false
  end
  local SafeZoneMargin = self:GetConfiguredSafeZoneMargin()
  return ParentSubModule.SafeRect:CalcEffectiveSafeRect(ViewportSize, SafeZoneMargin)
end

function c_UMG_Scenario_DynamicControllerBase:CalcSafeRectPosition(Widget, PositionX, PositionY, LogTag)
  if self.ScenarioUILayout and not self.bScenarioUILayout3DUI then
    self:RequestScenarioUILayout()
    return PositionX, PositionY
  end
  if nil == Widget then
    return PositionX, PositionY
  end
  local WidgetSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget)
  if nil == WidgetSlot then
    self:_WarnSafeRectOnce(LogTag, "CanvasSlot is nil")
    return PositionX, PositionY
  end
  local SubjectSize = WidgetSlot:GetSize()
  if nil == SubjectSize or SubjectSize.X <= 0 or SubjectSize.Y <= 0 then
    return PositionX, PositionY
  end
  local ViewportSize = self:GetSafeRectViewportSize()
  local SafeRectMin, SafeRectMax, bSafeRectValid, bBlackBorder = self:GetScenarioEffectiveSafeRect(ViewportSize)
  if not bSafeRectValid then
    self:_WarnSafeRectOnce(LogTag, "effective safe rect is invalid")
    return PositionX, PositionY
  end
  local Alignment = WidgetSlot:GetAlignment()
  local ViewportCenterX = ViewportSize.X * 0.5
  local ViewportCenterY = ViewportSize.Y * 0.5
  local AnchorScreenX = ViewportCenterX + PositionX
  local AnchorScreenY = ViewportCenterY + PositionY
  local SubjectLeft = AnchorScreenX - SubjectSize.X * Alignment.X
  local SubjectTop = AnchorScreenY - SubjectSize.Y * Alignment.Y
  local SubjectRight = SubjectLeft + SubjectSize.X
  local SubjectBottom = SubjectTop + SubjectSize.Y
  local SafeWidth = SafeRectMax.X - SafeRectMin.X
  local SafeHeight = SafeRectMax.Y - SafeRectMin.Y
  local bOverSizeX = SafeWidth < SubjectSize.X
  local bOverSizeY = SafeHeight < SubjectSize.Y
  local bOverflowX = SubjectLeft < SafeRectMin.X or SubjectRight > SafeRectMax.X
  local bOverflowY = SubjectTop < SafeRectMin.Y or SubjectBottom > SafeRectMax.Y
  if not bOverflowX and not bOverflowY then
    return PositionX, PositionY
  end
  if bOverSizeX or bOverSizeY then
    local OverSizeDesc = ""
    if bOverSizeX then
      OverSizeDesc = OverSizeDesc .. " width=" .. tostring(SubjectSize.X) .. ">safe=" .. tostring(SafeWidth)
    end
    if bOverSizeY then
      OverSizeDesc = OverSizeDesc .. " height=" .. tostring(SubjectSize.Y) .. ">safe=" .. tostring(SafeHeight)
    end
    self:_WarnSafeRectOnce(LogTag, "subject is larger than effective safe rect," .. OverSizeDesc)
  end
  local ResultX = PositionX
  if not bOverSizeX then
    if SubjectLeft < SafeRectMin.X then
      ResultX = PositionX + (SafeRectMin.X - SubjectLeft)
    elseif SubjectRight > SafeRectMax.X then
      ResultX = PositionX - (SubjectRight - SafeRectMax.X)
    end
  end
  local ResultY = PositionY
  if not bOverSizeY then
    if SubjectTop < SafeRectMin.Y then
      ResultY = PositionY + (SafeRectMin.Y - SubjectTop)
    elseif SubjectBottom > SafeRectMax.Y then
      ResultY = PositionY - (SubjectBottom - SafeRectMax.Y)
    end
  end
  if ResultX == PositionX and ResultY == PositionY then
    return PositionX, PositionY
  end
  _SP.Logger.Log(string.format("c_UMG_Scenario_DynamicControllerBase:CalcSafeRectPosition - %s raw=(%.1f,%.1f) fixed=(%.1f,%.1f) size=(%.1f,%.1f) safe=(%.1f,%.1f)~(%.1f,%.1f) blackBorder=%s", tostring(LogTag), PositionX, PositionY, ResultX, ResultY, SubjectSize.X, SubjectSize.Y, SafeRectMin.X, SafeRectMin.Y, SafeRectMax.X, SafeRectMax.Y, tostring(bBlackBorder)))
  return ResultX, ResultY
end

function c_UMG_Scenario_DynamicControllerBase:_WarnSafeRectOnce(LogTag, Message)
  self.SafeRectWarnedTags = self.SafeRectWarnedTags or {}
  local Key = tostring(LogTag)
  if self.SafeRectWarnedTags[Key] then
    return
  end
  self.SafeRectWarnedTags[Key] = true
  _SP.Logger.LogWarn("c_UMG_Scenario_DynamicControllerBase - " .. Key .. ": " .. tostring(Message))
end

return c_UMG_Scenario_DynamicControllerBase
