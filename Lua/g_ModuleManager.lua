local ModuleManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function ModuleManager:OnInitialize()
  self.profileName = "g_ModuleManager"
  self.CurrentModule = nil
  self.CurrentModuleType = _SP.CommonDefine.ModuleType.None
  self.CurrentModuleConfig = {}
  self.ModuleManagerConfig = require("Global/GlobalSystem/ModuleManager/ModuleManagerConfig")
  self.bIsSwitchModuleActiveList = false
  self.CurrentModuleSwitcher = nil
  self.Delegate_OnMainModuleInitializeOver = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnMainModuleUnInitializeOver = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnMainModuleInitNetDataOver = _SP.DeclarationUtil.LuaDelegate()
  self.CoreTickID = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnCoreTick)
end

function ModuleManager:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickID)
  if self.CurrentModule ~= nil then
    self.CurrentModule:OnUnInitialize()
    self.CurrentModule = nil
  end
  self.CurrentModuleType = _SP.CommonDefine.ModuleType.None
  self.CurrentModuleConfig = {}
end

function ModuleManager:OnCoreTick(DeltaTime)
  if self.CurrentModule ~= nil then
    self.CurrentModule:OnCoreTick_MainModuleBase(DeltaTime)
  end
  if self.bIsSwitchModuleActiveList == true then
    self.CurrentModuleSwitcher:OnCoreTick(DeltaTime)
  end
end

function ModuleManager:SwitchMainModule(ModuleType)
  local CurrentModuleType = _SP.CommonDefine.ModuleType.None
  if self.CurrentModule ~= nil then
    CurrentModuleType = self.CurrentModule:GetModuleType()
    if self.CurrentModule.bIsActive == true then
      self.CurrentModule:OnUnInitialize_MainModuleBase(self.CurrentModule:GetModuleType(), ModuleType)
    end
  end
  if ModuleType ~= _SP.CommonDefine.ModuleType.None then
    local ModuleConfig = _SP.CommonDefine.MainWorldTypeConfig[ModuleType]
    _SP.Logger.Log("ModuleManager:SwitchMainModule MainModulePath : " .. tostring(ModuleConfig.MainModulePath))
    if ModuleConfig.MainModulePath == "" then
      _SP.Logger.LogWarn("ModuleManager:SwitchMainModule EmptyModule Lua Path")
      self.CurrentModuleType = ModuleType
      return
    end
    _SP.Logger.Log("ModuleManager:SwitchMainModule Require Successful MainModulePath : " .. tostring(ModuleConfig.MainModulePath))
    local TargetModule = _SP.LuaClass_CustomConstruct(require(ModuleConfig.MainModulePath), "OnConstruct_MainModuleBase").New(CurrentModuleType, ModuleType, ModuleConfig.MainModulePath)
    self.CurrentModuleType = ModuleType
    self.CurrentModule = TargetModule
    _SP.DataManager:OnMainModuleSwitched()
    self.CurrentModuleConfig = TargetModule:GetMainModuleConfig()
  else
    self.CurrentModule = nil
    self.CurrentModuleType = _SP.CommonDefine.ModuleType.None
    self.CurrentModuleConfig = {}
  end
end

function ModuleManager:OnSceneSwitchOver()
end

function ModuleManager:InitializeMainModule()
  if self.CurrentModule ~= nil and type(self.CurrentModule.OnInitialize_MainModuleBase) == "function" then
    self.CurrentModule:OnInitialize_MainModuleBase()
  end
end

function ModuleManager:UnInitializeMainModule()
  if self.CurrentModule ~= nil and type(self.CurrentModule.OnInitialize_MainModuleBase) == "function" then
    self.CurrentModule:OnUnInitialize_MainModuleBase()
  end
  if nil ~= _SP.OwningGameInstance and nil ~= _SP.OwningGameInstance.ResetGlobalSystemPause then
    _SP.OwningGameInstance:ResetGlobalSystemPause()
  end
end

function ModuleManager:InitializeMainModuleNetworkData()
  if self.CurrentModule ~= nil and type(self.CurrentModule.OnInitializeNetworkData_MainModuleBase) == "function" then
    self.CurrentModule:OnInitializeNetworkData_MainModuleBase()
  end
end

function ModuleManager:OnMainModuleInitializeOver()
  self.Delegate_OnMainModuleInitializeOver:ExecuteIfBind()
end

function ModuleManager:OnMainModuleUnInitializeOver()
  self.Delegate_OnMainModuleUnInitializeOver:ExecuteIfBind()
end

function ModuleManager:OnMainModuleNetworkDataInitializeOver()
  self.Delegate_OnMainModuleInitNetDataOver:ExecuteIfBind()
end

function ModuleManager:StartSwitchSubModuleGroup(ActiveSubModuleGroupList, ClearSubModuleGroupList, SwitchParamTable)
  if self.CurrentModule ~= nil then
    self.CurrentModule:SwitchSubModuleGroupActive(ActiveSubModuleGroupList, ClearSubModuleGroupList, SwitchParamTable)
  end
end

function ModuleManager:GetSubModule(SubModuleName)
  if self.CurrentModule ~= nil then
    return self.CurrentModule:GetSubModule(SubModuleName)
  else
    return nil
  end
end

return ModuleManager
