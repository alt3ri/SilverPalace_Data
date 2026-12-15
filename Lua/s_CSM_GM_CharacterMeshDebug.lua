local s_CSM_GM_CharacterMeshDebug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DebugTabName = "CharacterMeshDebug"
local TARGET_SOURCES = {
  {
    Category = "SPCharacter",
    ClassName = "ASPGameCharacterBase"
  },
  {
    Category = "PlotActor",
    ClassName = "APlotActorBase"
  }
}
local NONE_OPTION = "None"
local NA_TEXT = "N/A"
local EMPTY_TEXT = "-"
local TEXT_ACTOR_CLASS = "ActorClass"
local TEXT_ACTOR_NAME = "ActorName"
local TEXT_LOCATION = "Location"
local TEXT_DRAW_GATE = "DrawGate"
local TEXT_MESH_PARAMS = "MeshParams"
local DRAW_COLOR = {
  x = 0.1,
  y = 1.0,
  z = 0.5,
  w = 1.0
}
local ZERO_ROTATOR = {
  pitch = 0.0,
  yaw = 0.0,
  roll = 0.0
}
local DRAW_LIFE_TIME = 0
local DRAW_THICKNESS = 2.0

local function ToText(Value)
  if nil == Value then
    return NA_TEXT
  end
  if type(Value) == "boolean" then
    return Value and "true" or "false"
  end
  return tostring(Value)
end

local function IsSameTargetList(OldList, NewList)
  if nil == OldList then
    return false
  end
  if #OldList ~= #NewList then
    return false
  end
  for i = 1, #NewList do
    local OldEntry = OldList[i]
    local NewEntry = NewList[i]
    if nil == OldEntry or nil == NewEntry then
      if OldEntry ~= NewEntry then
        return false
      end
    elseif OldEntry.Actor ~= NewEntry.Actor then
      return false
    end
  end
  return true
end

function s_CSM_GM_CharacterMeshDebug:OnConstruct(WaitingList)
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_GM_CharacterMeshDebug:OnInitialize(WaitingList)
  self.TargetList = nil
  self.SelectedIndex = 1
  self.SelectedActor = nil
  self.SelectedCategory = nil
end

function s_CSM_GM_CharacterMeshDebug:OnUnInitialize()
  if self.FastTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  self.TargetList = nil
  self.SelectedActor = nil
  self.SelectedCategory = nil
end

function s_CSM_GM_CharacterMeshDebug:OnClear(WaitingList)
end

function s_CSM_GM_CharacterMeshDebug:OnActive()
  self:InitializeDebugPanel()
end

function s_CSM_GM_CharacterMeshDebug:InitializeDebugPanel()
end

function s_CSM_GM_CharacterMeshDebug:GetDebugPanelController()
  local ViewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  if nil == ViewModel then
    return nil
  end
  return ViewModel:GetWidgetLuaObject("UMG_Common_DebugPanel")
end

function s_CSM_GM_CharacterMeshDebug:IsDebugPanelVisible()
  local Controller = self:GetDebugPanelController()
  if nil == Controller then
    return false
  end
  return Controller:GetCurMainTabName() == DebugTabName
end

function s_CSM_GM_CharacterMeshDebug:OnFastCoreTick(DeltaTime)
  if not self:IsDebugPanelVisible() then
    return
  end
  if self:RefreshTargetList() then
    self:SyncComboBoxOptions()
  end
  self:RefreshTextRows()
  self:DrawSelectedTarget()
end

function s_CSM_GM_CharacterMeshDebug:CollectTargets()
  local NewList = {
    {
      Actor = nil,
      Category = NONE_OPTION,
      Label = NONE_OPTION
    }
  }
  for _, Source in ipairs(TARGET_SOURCES) do
    local TargetClass = UE[Source.ClassName]
    if nil ~= TargetClass and nil ~= TargetClass.StaticClass then
      local Actors = UE.TArray(UE.AActor)
      UE.UGameplayStatics.GetAllActorsOfClass(_SP.GetWorld(), TargetClass.StaticClass(), Actors)
      local Count = Actors:Num()
      for i = 1, Count do
        local Actor = Actors:Get(i)
        if nil ~= Actor then
          NewList[#NewList + 1] = {
            Actor = Actor,
            Category = Source.Category,
            Label = Actor:GetName()
          }
        end
      end
    end
  end
  return NewList
end

function s_CSM_GM_CharacterMeshDebug:RefreshTargetList()
  local NewList = self:CollectTargets()
  if IsSameTargetList(self.TargetList, NewList) then
    return false
  end
  self.TargetList = NewList
  self:RelocateSelection()
  return true
end

function s_CSM_GM_CharacterMeshDebug:RelocateSelection()
  if self.SelectedActor == nil then
    self.SelectedIndex = 1
    return
  end
  if nil == self.TargetList then
    return
  end
  for i = 2, #self.TargetList do
    local Entry = self.TargetList[i]
    if nil ~= Entry and Entry.Actor == self.SelectedActor then
      self.SelectedIndex = i
      return
    end
  end
end

function s_CSM_GM_CharacterMeshDebug:SyncComboBoxOptions()
  local Options = {NONE_OPTION}
  if self.TargetList ~= nil then
    for i = 2, #self.TargetList do
      local Entry = self.TargetList[i]
      Options[#Options + 1] = nil ~= Entry and Entry.Label or "Unknown"
    end
  end
end

function s_CSM_GM_CharacterMeshDebug:OnTargetSelected(SelectedValue, SelectedIndex)
  self.SelectedIndex = SelectedIndex
  local Entry = self.TargetList and self.TargetList[SelectedIndex]
  if nil ~= Entry and nil ~= Entry.Actor then
    self.SelectedActor = Entry.Actor
    self.SelectedCategory = Entry.Category
  else
    self.SelectedActor = nil
    self.SelectedCategory = nil
  end
end

function s_CSM_GM_CharacterMeshDebug:GetSelectedTarget()
  local Actor = self.SelectedActor
  if nil == Actor then
    return nil
  end
  if UE.UKismetSystemLibrary.IsValid(Actor) ~= true then
    self.SelectedActor = nil
    self.SelectedCategory = nil
    return nil
  end
  return Actor
end

function s_CSM_GM_CharacterMeshDebug:DrawSelectedTarget()
  local Actor = self:GetSelectedTarget()
  if nil == Actor then
    return
  end
  if nil == _SP.DebugDrawUtil then
    return
  end
  local Origin = UE.FVector(0, 0, 0)
  local BoxExtent = UE.FVector(0, 0, 0)
  Actor:GetActorBounds(true, Origin, BoxExtent, false)
  local Center = {
    x = Origin.X,
    y = Origin.Y,
    z = Origin.Z
  }
  local Extent = {
    x = BoxExtent.X,
    y = BoxExtent.Y,
    z = BoxExtent.Z
  }
  _SP.DebugDrawUtil.DrawBox(Center, Extent, DRAW_COLOR, ZERO_ROTATOR, DRAW_LIFE_TIME, DRAW_THICKNESS)
end

function s_CSM_GM_CharacterMeshDebug:RefreshDrawGateRow()
  local bEnabled = _SP.DebugDrawUtil ~= nil and _SP.DebugDrawUtil.GetEnableShowTopLeftText() == true
  local Text = bEnabled and "ON" or "OFF (GMDebug.ini [DebugPanel] EnableTopLeftText)"
end

function s_CSM_GM_CharacterMeshDebug:RefreshTextRows()
  self:RefreshDrawGateRow()
  local Actor = self:GetSelectedTarget()
  if nil == Actor then
    return
  end
  local Location = Actor:K2_GetActorLocation()
end

function s_CSM_GM_CharacterMeshDebug:GetMappedShadowGroupId(Comp, RawId)
  if type(RawId) ~= "number" or RawId <= 0 then
    return RawId
  end
  local Owner = Comp:GetOwner()
  if nil == Owner then
    return NA_TEXT
  end
  local Level = Owner:GetLevel()
  if nil == Level then
    return NA_TEXT
  end
  return Level:GetMappedShadowGroupID(RawId)
end

function s_CSM_GM_CharacterMeshDebug:AppendMeshParamLines(Lines, Index, Comp)
  local bIsStaticMesh = Comp:IsA(UE.UStaticMeshComponent.StaticClass())
  local bIsSkeletalMesh = Comp:IsA(UE.USkeletalMeshComponent.StaticClass())
  local MeshType = "MeshComponent"
  if bIsStaticMesh then
    MeshType = "StaticMesh"
  elseif bIsSkeletalMesh then
    MeshType = "SkeletalMesh"
  end
  Lines[#Lines + 1] = string.format("  [%d] %s (%s)", Index, Comp:GetName(), MeshType)
  local ShadowGroupId = Comp.ShadowGroupId
  Lines[#Lines + 1] = string.format("      ShadowGroupId         : %s", ToText(ShadowGroupId))
  Lines[#Lines + 1] = string.format("      ShadowGroupIdMapped   : %s", ToText(self:GetMappedShadowGroupId(Comp, ShadowGroupId)))
  Lines[#Lines + 1] = string.format("      bForceMipStreaming    : %s", ToText(Comp.bForceMipStreaming))
  if bIsSkeletalMesh then
    Lines[#Lines + 1] = string.format("      ForcedLOD             : %s", ToText(Comp:GetForcedLOD()))
    Lines[#Lines + 1] = string.format("      CurrentLOD            : %s", ToText(Comp:GetPredictedLODLevel()))
    Lines[#Lines + 1] = string.format("      bDisallowNanite       : %s", NA_TEXT)
  elseif bIsStaticMesh then
    Lines[#Lines + 1] = string.format("      ForcedLodModel        : %s", ToText(Comp.ForcedLodModel))
    Lines[#Lines + 1] = string.format("      CurrentLOD            : %s", NA_TEXT)
    Lines[#Lines + 1] = string.format("      bDisallowNanite       : %s", ToText(Comp.bDisallowNanite))
  else
    Lines[#Lines + 1] = string.format("      ForcedLOD             : %s", NA_TEXT)
    Lines[#Lines + 1] = string.format("      CurrentLOD            : %s", NA_TEXT)
    Lines[#Lines + 1] = string.format("      bDisallowNanite       : %s", NA_TEXT)
  end
  Lines[#Lines + 1] = string.format("      bUseAttachParentBound : %s", ToText(Comp.bUseAttachParentBound))
  Lines[#Lines + 1] = string.format("      bReceivesDecals       : %s", ToText(Comp.bReceivesDecals))
  Lines[#Lines + 1] = string.format("      TriggerConditionalMask: %s", ToText(Comp:GetTriggerConditionalMask()))
end

function s_CSM_GM_CharacterMeshDebug:BuildMeshParamsText(Actor)
  local MeshComps = Actor:K2_GetComponentsByClass(UE.UMeshComponent.StaticClass())
  if nil == MeshComps then
    return NA_TEXT
  end
  local MeshCount = MeshComps:Num()
  if MeshCount <= 0 then
    return "(no UMeshComponent)"
  end
  local Lines = {}
  for i = 1, MeshCount do
    local Comp = MeshComps:Get(i)
    if nil ~= Comp then
      self:AppendMeshParamLines(Lines, i, Comp)
    end
  end
  return table.concat(Lines, "\n")
end

return s_CSM_GM_CharacterMeshDebug
