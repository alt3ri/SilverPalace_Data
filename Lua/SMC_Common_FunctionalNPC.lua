local SMC_Common_FunctionalNPC = {}
SMC_Common_FunctionalNPC.FindNearByRegionRange = 12800
SMC_Common_FunctionalNPC.PauseTypes = {
  [UE.ESPGameSystemPauseType.UIOpen] = true,
  [UE.ESPGameSystemPauseType.EnterBattle] = true
}
SMC_Common_FunctionalNPC.FunctionalNPCConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCConfig)[1]
SMC_Common_FunctionalNPC.NormalConversationNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_NormalConversationNPC_Instance"
SMC_Common_FunctionalNPC.HorseRaceInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/It_Common_HorseRacdNPC_Instance"
SMC_Common_FunctionalNPC.CaseInspectNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_CaseInspectNPC_Instance"
SMC_Common_FunctionalNPC.WorldDungeonNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_WorldDungeonNPC_Instance"
SMC_Common_FunctionalNPC.BillboardInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_Billboard_Instance"
SMC_Common_FunctionalNPC.ObserveboardInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_Observeboard_Instance"
SMC_Common_FunctionalNPC.SavePointNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_SavePointNPC_Instance"
SMC_Common_FunctionalNPC.TeleportPointNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_TeleportPointNPC_Instance"
SMC_Common_FunctionalNPC.MailBoxNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/It_Common_MailBox_Instance"
SMC_Common_FunctionalNPC.GuideNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/It_Common_GuideNPC_Instance"
SMC_Common_FunctionalNPC.CompanionNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_CompanionNPC_Instance"
SMC_Common_FunctionalNPC.SequencePlayerInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/It_Common_SequencePlayer_Instance"
SMC_Common_FunctionalNPC.TaskNPCInstanceLuaTablePath = "Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/It_Common_TaskNPC_Instance"
SMC_Common_FunctionalNPC.CollisionMaterialPath = "/Game/LogicRes/DevelopGame/AsyncTrace/PhysicsMaterial/SPAsyncTrace_FunctionalNPC.SPAsyncTrace_FunctionalNPC"
SMC_Common_FunctionalNPC.AsyncTraceType = "AsyncTrace"
SMC_Common_FunctionalNPC.FunctionNPCModuleName = "FunctionNPC"
SMC_Common_FunctionalNPC.CaseInspectNPCPoolSize = 20
SMC_Common_FunctionalNPC.ObserveboardPoolSize = 20
SMC_Common_FunctionalNPC.BillboardPoolSize = 50
SMC_Common_FunctionalNPC.NormalConversationObjectPoolSize = 20
SMC_Common_FunctionalNPC.HorseRaceNPCObjectPoolSize = 2
SMC_Common_FunctionalNPC.WorldDungeonNPCObjectPoolSize = 1
SMC_Common_FunctionalNPC.SavePointObjectPoolSize = 20
SMC_Common_FunctionalNPC.TeleportPointObjectPoolSize = 20
SMC_Common_FunctionalNPC.MailBoxObjectPoolSize = 1
SMC_Common_FunctionalNPC.GuideNPCObjectPoolSize = 20
SMC_Common_FunctionalNPC.CompanionNPCObjectPoolSize = 5
SMC_Common_FunctionalNPC.SequencePlayerObjectPoolSize = 20
SMC_Common_FunctionalNPC.TaskNPCObjectPoolSize = 20
SMC_Common_FunctionalNPC.FunctionalNPCUnloadPerFrame = 3
SMC_Common_FunctionalNPC.FunctionalNPCSpawnGateCheckInterval = 0.1
SMC_Common_FunctionalNPC.FunctionalNPCTemplateTableName = {}
SMC_Common_FunctionalNPC.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      MaxDistance = 15000,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      MaxDistanceHysteresisOut = 1.2,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      MaxDistance = 12500,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      MaxDistanceHysteresisOut = 1.2,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      MaxDistance = 10000,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      MaxDistanceHysteresisOut = 1.2,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      MaxDistance = 7500,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      MaxDistanceHysteresisOut = 1.2,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      MaxDistance = 5000,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      MaxDistanceHysteresisOut = 1.2,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      MaxDistance = 2200,
      MaxDistanceHysteresisOut = 1.15,
      CullingCheckInterval = 0.2,
      MaxActiveActorNPCCount = 25,
      LoadDistance = 2200,
      UnloadDistance = 2300
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      MaxDistance = 2000,
      MaxDistanceHysteresisOut = 1.15,
      CullingCheckInterval = 0.2,
      MaxActiveActorNPCCount = 20,
      LoadDistance = 2000,
      UnloadDistance = 2100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      MaxDistance = 1800,
      MaxDistanceHysteresisOut = 1.15,
      CullingCheckInterval = 0.2,
      MaxActiveActorNPCCount = 15,
      LoadDistance = 1800,
      UnloadDistance = 1900
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      MaxDistance = 1400,
      MaxDistanceHysteresisOut = 1.15,
      CullingCheckInterval = 0.2,
      LoadDistance = 1400,
      UnloadDistance = 1500,
      MaxActiveActorNPCCount = 10
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      MaxDistance = 1000,
      MaxDistanceHysteresisOut = 1.15,
      CullingCheckInterval = 0.2,
      LoadDistance = 1000,
      UnloadDistance = 1100,
      MaxActiveActorNPCCount = 5
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      MaxDistance = 15000,
      MaxDistanceHysteresisOut = 1.2,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      MaxDistance = 12500,
      MaxDistanceHysteresisOut = 1.2,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      MaxDistance = 10000,
      MaxDistanceHysteresisOut = 1.2,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      MaxDistance = 7500,
      MaxDistanceHysteresisOut = 1.2,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      MaxDistance = 5000,
      MaxDistanceHysteresisOut = 1.2,
      LoadDistance = 15100,
      UnloadDistance = 15200,
      CullingCheckInterval = 0.1,
      MaxActiveActorNPCCount = 100
    }
  },
  [-1] = {
    MaxDistance = 15000,
    MaxDistanceHysteresisOut = 1.2,
    CullingCheckInterval = 0.1
  }
}
return SMC_Common_FunctionalNPC
