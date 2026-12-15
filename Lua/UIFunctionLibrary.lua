local UIFunctionLibrary = {}

function UIFunctionLibrary:GetDropRewardShow(DropID)
  local DropRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DropTable_System, DropID)
  if nil == DropRow then
    DropRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DropTable_Mono, DropID)
  end
  if DropRow then
    if 1 == DropRow.ShowType then
      return DropRow.FixedDrop
    elseif 2 == DropRow.ShowType then
      return DropRow.RewardShow
    end
  end
  _SP.Logger.LogFormat("UIFunctionLibrary:GetDropRewardShow DropID not found: %s", tostring(DropID))
end

return UIFunctionLibrary
