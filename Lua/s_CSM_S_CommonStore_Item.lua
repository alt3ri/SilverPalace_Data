local s_CSM_S_CommonStore_Item = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/CommonStore/s_CSM_S_CommonStoreBase")

function s_CSM_S_CommonStore_Item:_GetLogTag()
  return "s_CSM_S_CommonStore_Item"
end

function s_CSM_S_CommonStore_Item:_GetChargeType()
  return _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreItem
end

function s_CSM_S_CommonStore_Item:_GetStoreTableType()
  return _SP.DataManager.DBConfig.TableType.P_StoreTable_Item
end

return s_CSM_S_CommonStore_Item
