local s_CSM_S_CommonStore_Gift = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/CommonStore/s_CSM_S_CommonStoreBase")

function s_CSM_S_CommonStore_Gift:_GetLogTag()
  return "s_CSM_S_CommonStore_Gift"
end

function s_CSM_S_CommonStore_Gift:_GetChargeType()
  return _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
end

function s_CSM_S_CommonStore_Gift:_GetStoreTableType()
  return _SP.DataManager.DBConfig.TableType.P_StoreTable_Gift
end

return s_CSM_S_CommonStore_Gift
