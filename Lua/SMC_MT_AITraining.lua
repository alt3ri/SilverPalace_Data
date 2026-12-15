local SMC_MT_AITraining = {}
SMC_MT_AITraining.NPCDebugSystemConfigPath = "/Game/LogicRes/DevelopGame/BattleDevelop/WorldConfig/System/NPCDebug/DA_NPCDebugSystemConfig.DA_NPCDebugSystemConfig"
SMC_MT_AITraining.GMEditableAttributeConfig = {
  {
    name = "\232\161\128\233\135\143",
    type = UE.ESPAttributeType.HP
  },
  {
    name = "\231\156\169\230\153\149\229\128\188",
    type = UE.ESPAttributeType.Stun
  },
  {
    name = "\230\148\187\229\135\187\229\138\155",
    type = UE.ESPAttributeType.ATK
  },
  {
    name = "\233\152\178\229\190\161\229\138\155",
    type = UE.ESPAttributeType.DEF
  },
  {
    name = "\230\138\164\231\155\190\229\128\188",
    type = UE.ESPAttributeType.SHIELD
  }
}
SMC_MT_AITraining.GMElementStateConfig = {
  {
    name = "Fire",
    type = UE.ESPElementStateType.Fire
  },
  {
    name = "Ice",
    type = UE.ESPElementStateType.Ice
  },
  {
    name = "Thunder",
    type = UE.ESPElementStateType.Thunder
  },
  {
    name = "Gravity",
    type = UE.ESPElementStateType.Gravity
  },
  {
    name = "Radiation",
    type = UE.ESPElementStateType.Radiation
  },
  {
    name = "Silver",
    type = UE.ESPElementStateType.Silver
  },
  {
    name = "BlackIron",
    type = UE.ESPElementStateType.BlackIron
  }
}
return SMC_MT_AITraining
