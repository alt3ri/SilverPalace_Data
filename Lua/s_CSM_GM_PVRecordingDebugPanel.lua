local s_CSM_GM_PVRecordingDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DebugTabName = "PVRecording"
local FloatClampLimit = 3.4E38
local DebugPanelPath = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"
local PVRecordingEPList = {
  "EP_IN_BATTLE_LOOK_INPUT",
  "EP_IN_BATTLE_STRAFE_LOOK_INPUT",
  "EP_EXPLORE_LOOK_INPUT",
  "EP_EXPLORE_STRAFE_LOOK_INPUT",
  "EP_ROLE_DYNAMIC_LOOK_INPUT",
  "EP_VEHICLE_EXPLORE_LOOK_INPUT",
  "EP_VEHICLE_EXPLORE_STRAFE_LOOK_INPUT",
  "EP_VEHICLE_EXPLORE_FLY_LOOK_INPUT",
  "EP_IN_BATTLE_FOCUS",
  "EP_IN_BATTLE_STRAFE_FOCUS",
  "EP_EXPLORE_FOCUS",
  "EP_VEHICLE_EXPLORE_FOCUS",
  "EP_IN_BATTLE_SMART_LOCK",
  "EP_IN_BATTLE_SOFT_LOCK",
  "EP_IN_BATTLE_HARD_LOCK"
}

local function LogWarning(Message)
  if _SP.Logger.LogWarning then
    _SP.Logger.LogWarning(Message)
  else
    _SP.Logger.LogWarn(Message)
  end
end

local function IsFunctionLibraryAvailable()
  return UE ~= nil and nil ~= UE.USPRuntimeDroneViewFunctionLibrary
end

local function IsCameraModifierFunctionLibraryAvailable()
  return UE ~= nil and nil ~= UE.USPPVRecordCameraModifierFunctionLibrary
end

local function QueryDroneViewActive()
  if not IsFunctionLibraryAvailable() then
    return false
  end
  local CallSucceeded, Result = pcall(function()
    return UE.USPRuntimeDroneViewFunctionLibrary.IsDroneViewActive(_SP.GetWorld())
  end)
  if not CallSucceeded then
    LogWarning("Failed to query PVRecording state: " .. tostring(Result))
    return false
  end
  return true == Result
end

local function QueryCameraModifierActive()
  if not IsCameraModifierFunctionLibraryAvailable() then
    return false
  end
  local CallSucceeded, Result = pcall(function()
    return UE.USPPVRecordCameraModifierFunctionLibrary.IsPVRecordCameraModifierActive(_SP.GetWorld())
  end)
  if not CallSucceeded then
    LogWarning("Failed to query PVRecordCameraModifier state: " .. tostring(Result))
    return false
  end
  return true == Result
end

local function SetPVRecordingEPDebugIgnore(Enabled)
  local CameraDebuggerSystem = _SP.CameraDebuggerSystem
  if nil == CameraDebuggerSystem then
    LogWarning("PVRecording CameraDebuggerSystem is nil; EP nodes were not updated")
    return
  end
  for _, EPName in ipairs(PVRecordingEPList) do
    CameraDebuggerSystem:EnableEPDebugIgnoreByName(Enabled, EPName)
  end
end

local function GetDisplayName(Field)
  if Field.DisplayName and Field.DisplayName ~= "" then
    return Field.DisplayName
  end
  return Field.Name
end

local function GetArrayValues(Array)
  if nil == Array then
    return {}
  end
  if type(Array) == "table" then
    return Array
  end
  return Array:ToTable()
end

function s_CSM_GM_PVRecordingDebugPanel:OnInitialize()
  self.SessionActionMessage = "Ready"
  self.PVRecordCameraModifierActionMessage = "Ready"
  self:LoadConfigData()
  self:RebuildControls(false)
end

function s_CSM_GM_PVRecordingDebugPanel:LoadConfigData()
  if not IsFunctionLibraryAvailable() then
    self.ConfigInstance = nil
    self.FieldsMetadata = nil
  else
    local World = _SP.GetWorld()
    self.ConfigInstance = UE.USPRuntimeDroneViewFunctionLibrary.GetConfig(World)
    if self.ConfigInstance == nil then
      self.FieldsMetadata = nil
    else
      self.FieldsMetadata = UE.USPRuntimeDroneViewFunctionLibrary.GetFieldsMetadata(World)
    end
  end
  self:LoadModifierConfigData()
end

function s_CSM_GM_PVRecordingDebugPanel:LoadModifierConfigData()
  if not IsCameraModifierFunctionLibraryAvailable() then
    self.ModifierConfigInstance = nil
    self.ModifierFieldsMetadata = nil
    return
  end
  local World = _SP.GetWorld()
  local CallSucceeded, ConfigInstance = pcall(function()
    return UE.USPPVRecordCameraModifierFunctionLibrary.GetConfig(World)
  end)
  if not CallSucceeded or nil == ConfigInstance then
    self.ModifierConfigInstance = nil
    self.ModifierFieldsMetadata = nil
    return
  end
  self.ModifierConfigInstance = ConfigInstance
  local MetadataSucceeded, FieldsMetadata = pcall(function()
    return UE.USPPVRecordCameraModifierFunctionLibrary.GetFieldsMetadata(World)
  end)
  if MetadataSucceeded then
    self.ModifierFieldsMetadata = FieldsMetadata
  else
    self.ModifierFieldsMetadata = nil
  end
end

function s_CSM_GM_PVRecordingDebugPanel:ClearTabControls()
  local DebugPanel = require(DebugPanelPath)
  local MainTab = DebugPanel:GetOrAddMainTabTable(DebugTabName)
  MainTab.content = {}
end

function s_CSM_GM_PVRecordingDebugPanel:MakeConfigContext(Instance, Fields, TitlePrefix)
  return {
    Instance = Instance,
    Fields = Fields,
    TitlePrefix = TitlePrefix or "",
    UsedControlTitles = {},
    FieldControlTitles = {}
  }
end

function s_CSM_GM_PVRecordingDebugPanel:RenderConfigSection(Context, StatusLabel, ResetHandler)
  local FieldsMetadata = GetArrayValues(Context.Fields)
  if 0 == #FieldsMetadata then
    return false
  end
  local CreatedCount = 0
  for Index = 1, #FieldsMetadata do
    local Field = FieldsMetadata[Index]
    local Success, Created = pcall(self.AddFieldControl, self, Field, Context)
    if Success and Created then
      CreatedCount = CreatedCount + 1
    else
      local ErrorMessage = Success and "invalid field metadata" or tostring(Created)
      self:AddFieldError(Field, ErrorMessage)
    end
  end
  if 0 == CreatedCount then
    return false
  end
  return true
end

function s_CSM_GM_PVRecordingDebugPanel:RebuildControls(RefreshVisiblePanel)
  self:ClearTabControls()
  local IsActive = QueryDroneViewActive()
  local IsCameraModifierActive = QueryCameraModifierActive()
  if IsActive then
  elseif not IsCameraModifierActive then
  end
  if IsCameraModifierActive then
  elseif not IsActive then
  end
  if self.ConfigInstance ~= nil then
    local DroneViewContext = self:MakeConfigContext(self.ConfigInstance, self.FieldsMetadata, "PVRecording ")
    self:RenderConfigSection(DroneViewContext, "PVRecording Config", self.OnResetConfig)
  else
  end
  if IsCameraModifierActive and nil ~= self.ModifierConfigInstance then
    local ModifierContext = self:MakeConfigContext(self.ModifierConfigInstance, self.ModifierFieldsMetadata, "PVRecordCameraModifier ")
    self:RenderConfigSection(ModifierContext, "PVRecordCameraModifier Config", self.OnResetModifierConfig)
  else
  end
  if RefreshVisiblePanel then
    self:RefreshVisiblePanel()
  end
end

function s_CSM_GM_PVRecordingDebugPanel:CompleteSessionAction(Success, ErrorMessage, SuccessMessage, FallbackErrorMessage)
  if true == Success then
    self.SessionActionMessage = SuccessMessage
  elseif type(ErrorMessage) == "string" and "" ~= ErrorMessage then
    self.SessionActionMessage = ErrorMessage
    LogWarning(ErrorMessage)
  else
    self.SessionActionMessage = FallbackErrorMessage
    LogWarning(FallbackErrorMessage)
  end
  self:LoadConfigData()
  self:RebuildControls(true)
end

function s_CSM_GM_PVRecordingDebugPanel:SyncEPDebugIgnoreWithSession()
  local IsActive = false
  if IsFunctionLibraryAvailable() then
    IsActive = UE.USPRuntimeDroneViewFunctionLibrary.IsDroneViewActive(_SP.GetWorld())
  end
  SetPVRecordingEPDebugIgnore(IsActive)
end

function s_CSM_GM_PVRecordingDebugPanel:OnEnterPVRecording()
  if not IsFunctionLibraryAvailable() then
    self:CompleteSessionAction(false, "USPRuntimeDroneViewFunctionLibrary is not available", "", "Enter PVRecording failed")
    return
  end
  if QueryCameraModifierActive() then
    self:CompleteSessionAction(false, "PVRecordCameraModifier is active; exit it before entering PVRecording", "", "Enter PVRecording failed")
    return
  end
  local CallSucceeded, Success, ErrorMessage = pcall(function()
    return UE.USPRuntimeDroneViewFunctionLibrary.OpenDroneView(_SP.GetWorld(), nil)
  end)
  if not CallSucceeded then
    ErrorMessage = tostring(Success)
    Success = false
  end
  self:SyncEPDebugIgnoreWithSession()
  self:CompleteSessionAction(Success, ErrorMessage, "Enter PVRecording succeeded", "Enter PVRecording failed")
end

function s_CSM_GM_PVRecordingDebugPanel:OnExitPVRecording()
  if not IsFunctionLibraryAvailable() then
    self:CompleteSessionAction(false, "USPRuntimeDroneViewFunctionLibrary is not available", "", "Exit PVRecording failed")
    return
  end
  local CallSucceeded, Success, ErrorMessage = pcall(function()
    return UE.USPRuntimeDroneViewFunctionLibrary.CloseDroneView(_SP.GetWorld(), nil)
  end)
  if not CallSucceeded then
    ErrorMessage = tostring(Success)
    Success = false
  end
  self:SyncEPDebugIgnoreWithSession()
  self:CompleteSessionAction(Success, ErrorMessage, "Exit PVRecording succeeded", "Exit PVRecording failed")
end

function s_CSM_GM_PVRecordingDebugPanel:CompletePVRecordCameraModifierAction(Success, ErrorMessage, SuccessMessage, FallbackErrorMessage)
  if true == Success then
    self.PVRecordCameraModifierActionMessage = SuccessMessage
  elseif type(ErrorMessage) == "string" and "" ~= ErrorMessage then
    self.PVRecordCameraModifierActionMessage = ErrorMessage
    LogWarning(ErrorMessage)
  else
    self.PVRecordCameraModifierActionMessage = FallbackErrorMessage
    LogWarning(FallbackErrorMessage)
  end
  if true == Success then
    self:LoadModifierConfigData()
  end
  self:RebuildControls(true)
end

function s_CSM_GM_PVRecordingDebugPanel:OnEnterPVRecordCameraModifier()
  if not IsCameraModifierFunctionLibraryAvailable() then
    self:CompletePVRecordCameraModifierAction(false, "USPPVRecordCameraModifierFunctionLibrary is not available", "", "Enter PVRecordCameraModifier failed")
    return
  end
  if QueryDroneViewActive() then
    self:CompletePVRecordCameraModifierAction(false, "PVRecording is active; exit PVRecording before entering PVRecordCameraModifier", "", "Enter PVRecordCameraModifier failed")
    return
  end
  local CallSucceeded, Success, ErrorMessage = pcall(function()
    return UE.USPPVRecordCameraModifierFunctionLibrary.OpenPVRecordCameraModifier(_SP.GetWorld(), nil)
  end)
  if not CallSucceeded then
    ErrorMessage = tostring(Success)
    Success = false
  end
  self:CompletePVRecordCameraModifierAction(Success, ErrorMessage, "Enter PVRecordCameraModifier succeeded", "Enter PVRecordCameraModifier failed")
end

function s_CSM_GM_PVRecordingDebugPanel:OnExitPVRecordCameraModifier()
  if not IsCameraModifierFunctionLibraryAvailable() then
    self:CompletePVRecordCameraModifierAction(false, "USPPVRecordCameraModifierFunctionLibrary is not available", "", "Exit PVRecordCameraModifier failed")
    return
  end
  local CallSucceeded, Success, ErrorMessage = pcall(function()
    return UE.USPPVRecordCameraModifierFunctionLibrary.ClosePVRecordCameraModifier(_SP.GetWorld(), nil)
  end)
  if not CallSucceeded then
    ErrorMessage = tostring(Success)
    Success = false
  end
  self:CompletePVRecordCameraModifierAction(Success, ErrorMessage, "Exit PVRecordCameraModifier succeeded", "Exit PVRecordCameraModifier failed")
end

function s_CSM_GM_PVRecordingDebugPanel:GetControlTitle(Field, Context)
  local Title = (Context.TitlePrefix or "") .. GetDisplayName(Field)
  if Context.UsedControlTitles[Title] then
    Title = string.format("%s (%s)", Title, Field.Name)
  end
  Context.UsedControlTitles[Title] = true
  return Title
end

function s_CSM_GM_PVRecordingDebugPanel:AddFieldControl(Field, Context)
  if nil == Field or nil == Field.Name or Field.Name == "" then
    return false
  end
  local ReadSuccess, CurrentValue = self:ReadFieldValue(Field, Context)
  if not ReadSuccess then
    return false
  end
  local ControlTitle = self:GetControlTitle(Field, Context)
  Context.FieldControlTitles[Field.Name] = ControlTitle
  self:EchoFieldValue(Field, CurrentValue)
  if Field.Type == "bool" then
    return true
  end
  if Field.Type == "float" or Field.Type == "int32" or Field.Type == "string" then
    local Input = {
      type = "input",
      hinttext = Field.ToolTip or "",
      value = tostring(CurrentValue),
      width = 300
    }
    return true
  end
  if Field.Type == "enum" then
    return self:AddEnumControl(Field, ControlTitle, CurrentValue, Context)
  end
  LogWarning(string.format("PVRecording config field '%s' has unsupported type '%s'", tostring(Field.Name), tostring(Field.Type)))
  return false
end

function s_CSM_GM_PVRecordingDebugPanel:AddEnumControl(Field, ControlTitle, CurrentValue, Context)
  local Options = {}
  local ValuesByDisplayName = {}
  local SelectedOption
  local NumericCurrentValue = tonumber(CurrentValue)
  local EnumValues = GetArrayValues(Field.EnumValues)
  for Index = 1, #EnumValues do
    local EncodedValue = EnumValues[Index]
    local DisplayName, RawValue = string.match(EncodedValue, "^(.-)|(-?%d+)$")
    local NumericValue = tonumber(RawValue)
    if DisplayName and "" ~= DisplayName and NumericValue then
      Options[#Options + 1] = DisplayName
      ValuesByDisplayName[DisplayName] = NumericValue
      if NumericCurrentValue == NumericValue then
        SelectedOption = DisplayName
      end
    end
  end
  if 0 == #Options then
    return false
  end
  SelectedOption = SelectedOption or Options[1]
  return true
end

function s_CSM_GM_PVRecordingDebugPanel:OnInputChanged(Field, InputValue, Context)
  if Field.Type == "string" then
    self:WriteFieldValue(Field, InputValue or "", Context)
    return
  end
  local NumericValue = tonumber(InputValue)
  if nil == NumericValue then
    self:EchoCurrentFieldValue(Field, Context)
    return
  end
  if Field.ClampMin and Field.ClampMin > -FloatClampLimit then
    NumericValue = math.max(NumericValue, Field.ClampMin)
  end
  if Field.ClampMax and Field.ClampMax < FloatClampLimit then
    NumericValue = math.min(NumericValue, Field.ClampMax)
  end
  if Field.Type == "int32" then
    NumericValue = math.modf(NumericValue)
  end
  self:WriteFieldValue(Field, NumericValue, Context)
end

function s_CSM_GM_PVRecordingDebugPanel:ReadFieldValue(Field, Context)
  local ConfigInstance = Context and Context.Instance or self.ConfigInstance
  if nil == ConfigInstance then
    return false, nil
  end
  local Success, Value = pcall(function()
    return ConfigInstance[Field.Name]
  end)
  if not Success then
    LogWarning(string.format("Failed to read PVRecording config field '%s': %s", tostring(Field.Name), tostring(Value)))
  end
  return Success, Value
end

function s_CSM_GM_PVRecordingDebugPanel:WriteFieldValue(Field, Value, Context)
  local ConfigInstance = Context and Context.Instance or self.ConfigInstance
  if nil == ConfigInstance then
    return false
  end
  local Success, ErrorMessage = pcall(function()
    ConfigInstance[Field.Name] = Value
  end)
  if not Success then
    LogWarning(string.format("Failed to write PVRecording config field '%s': %s", tostring(Field.Name), tostring(ErrorMessage)))
    self:EchoCurrentFieldValue(Field, Context)
    return false
  end
  self:EchoCurrentFieldValue(Field, Context)
  return true
end

function s_CSM_GM_PVRecordingDebugPanel:EchoCurrentFieldValue(Field, Context)
  local Success, CurrentValue = self:ReadFieldValue(Field, Context)
  if Success then
    self:EchoFieldValue(Field, CurrentValue)
  end
end

function s_CSM_GM_PVRecordingDebugPanel:EchoFieldValue(Field, Value)
end

function s_CSM_GM_PVRecordingDebugPanel:AddFieldError(Field, ErrorMessage)
  local FieldName = Field and Field.Name or "Unknown"
  LogWarning(string.format("Failed to create PVRecording config control for '%s': %s", tostring(FieldName), tostring(ErrorMessage)))
end

function s_CSM_GM_PVRecordingDebugPanel:SyncVisibleInputValues()
  local DebugPanel = require(DebugPanelPath)
  local FieldsMetadata = GetArrayValues(self.FieldsMetadata)
  for Index = 1, #FieldsMetadata do
    local Field = FieldsMetadata[Index]
    if Field.Type == "float" or Field.Type == "int32" or Field.Type == "string" then
      local Success, CurrentValue = self:ReadFieldValue(Field)
      local ControlTitle = self.FieldControlTitles and self.FieldControlTitles[Field.Name]
      if Success and ControlTitle then
        DebugPanel:EditInputButton({
          DebugTabName,
          ControlTitle,
          {
            {
              index = 1,
              value = tostring(CurrentValue)
            }
          }
        })
      end
    end
  end
end

function s_CSM_GM_PVRecordingDebugPanel:OnResetConfig()
  self.ConfigInstance = nil
  if IsFunctionLibraryAvailable() then
    UE.USPRuntimeDroneViewFunctionLibrary.RecreateConfigInstance(_SP.GetWorld())
  end
  self:LoadConfigData()
  self:RebuildControls(true)
end

function s_CSM_GM_PVRecordingDebugPanel:OnResetModifierConfig()
  self.ModifierConfigInstance = nil
  self.ModifierFieldsMetadata = nil
  if IsCameraModifierFunctionLibraryAvailable() then
    pcall(function()
      UE.USPPVRecordCameraModifierFunctionLibrary.RecreateConfig(_SP.GetWorld())
    end)
  end
  self:LoadModifierConfigData()
  self:RebuildControls(true)
end

function s_CSM_GM_PVRecordingDebugPanel:RefreshVisiblePanel()
  local ViewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  local Controller = ViewModel and ViewModel:GetWidgetLuaObject("UMG_Common_DebugPanel")
  if nil == Controller or Controller:GetCurMainTabName() ~= DebugTabName then
    return
  end
  local WidgetBP = Controller.WidgetBP
  if nil == WidgetBP or not WidgetBP:IsValid() then
    return
  end
  local ContentPanel = WidgetBP.ContentPanel
  if nil == ContentPanel or not ContentPanel:IsValid() then
    return
  end
  local BindIDTable = Controller.BindIDTable or {}
  for i = #BindIDTable, 1, -1 do
    local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, BindIDTable[i])
    if ok and false ~= result then
      table.remove(BindIDTable, i)
    else
      LogWarning("PVRecording failed to release delegate: " .. tostring(result))
    end
  end
  Controller.BindIDTable = BindIDTable
  if #BindIDTable > 0 then
    return false
  end
  Controller.CurrentContentBox = nil
  ContentPanel:ClearChildren()
  local WidgetParserModule = Controller:GetOtherSubModule("WidgetParser")
  local MetaTable = getmetatable(Controller)
  local MainTab = Controller:GetOrAddMainTabTable(DebugTabName)
  if nil == WidgetParserModule or nil == MetaTable then
    return
  end
  local ContentBox
  Controller.BindIDTable, MetaTable.Super.RetTextWidgetTable, ContentBox = WidgetParserModule:ParseContentBox(MainTab, Controller.PanelBaseData)
  if ContentBox then
    Controller.CurrentContentBox = ContentBox
    ContentPanel:AddChild(ContentBox)
    local Slot = ContentBox.Slot
    if Slot then
      Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
      Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    end
  end
end

function s_CSM_GM_PVRecordingDebugPanel:OnUnInitialize()
  self.ConfigInstance = nil
  self.FieldsMetadata = nil
  self.ModifierConfigInstance = nil
  self.ModifierFieldsMetadata = nil
  self.FieldControlTitles = nil
  self.SessionActionMessage = nil
  self.PVRecordCameraModifierActionMessage = nil
end

return s_CSM_GM_PVRecordingDebugPanel
