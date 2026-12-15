local SM_Balatro_ClientProto = {}
SM_Balatro_ClientProto.SnapshotProtoSchema = [[
    syntax = "proto3";
    package balatro_client;

    message CardSnapshot {
        uint32 number      = 1;
        uint32 suit        = 2;
        uint32 buff_type   = 3;
        uint32 buff_value  = 4;
        uint32 edition     = 5;
        uint32 seal        = 6;
        int32  extra_bonus = 7;
    }

    message DeckDiff {
        repeated CardSnapshot added    = 1;
        repeated CardSnapshot removed  = 2;
        repeated CardSnapshot modified = 3;
    }

    message JokerCustomKV {
        string key   = 1;
        int32  value = 2;
    }

    message JokerMod {
        uint32 slot_index      = 1;
        int32  chips           = 2;
        int32  mult            = 3;
        uint32 mult_multiplier = 4;
        int32  money           = 5;
        uint32 joker_id        = 6;
        repeated JokerCustomKV custom_state = 7;
    }

    message HandLevel {
        uint32 hand_type = 1;
        uint32 level     = 2;
    }

    message EditionCount {
        uint32 edition = 1;
        uint32 count   = 2;
    }

    message UsedPlanetTypes {
        uint32 type    = 1;
        uint32 count   = 2;
    }

    message ClientSnapshot {
        DeckDiff              deck_diff        = 1;
        repeated JokerMod     joker_mods       = 2;
        repeated HandLevel    hand_levels      = 3;
        repeated uint32       played_hands     = 4;
        uint64                max_hand_score   = 5;
        repeated EditionCount edition_cards    = 6;
        uint32                total_played     = 7;
        uint32                total_discarded  = 8;
        repeated UsedPlanetTypes used_planet   = 9;
    }
]]
SM_Balatro_ClientProto.SnapshotProtoMessage = "balatro_client.ClientSnapshot"
local dkjson = require("Util/Json/dkjson")

function SM_Balatro_ClientProto.BuildTrackParamsFromSnapshot(snapshotBytes, stageId, roundIndex, finalMoney, runUid)
  if not snapshotBytes or "" == snapshotBytes then
    return nil
  end
  local snapshot = _SP.pb.decode(SM_Balatro_ClientProto.SnapshotProtoMessage, snapshotBytes)
  if not snapshot then
    return nil
  end
  local playedHandsMap = {}
  for _, handType in ipairs(snapshot.played_hands or {}) do
    playedHandsMap[handType] = (playedHandsMap[handType] or 0) + 1
  end
  local jokerIds = {}
  for _, mod in ipairs(snapshot.joker_mods or {}) do
    if mod.joker_id and mod.joker_id > 0 then
      table.insert(jokerIds, mod.joker_id)
    end
  end
  local result_info = dkjson.encode({
    max_hand_score = snapshot.max_hand_score or 0,
    total_played = snapshot.total_played or 0,
    total_discarded = snapshot.total_discarded or 0,
    final_money = finalMoney or 0,
    played_hands = playedHandsMap,
    joker_ids = jokerIds
  })
  local cardEntries = {}
  for _, entry in ipairs(snapshot.hand_levels or {}) do
    table.insert(cardEntries, {
      card_list = entry.hand_type,
      card_level = entry.level,
      card_times = playedHandsMap[entry.hand_type] or 0
    })
  end
  local card_info = dkjson.encode(cardEntries)
  local characterId = 0
  local levelData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, stageId)
  if levelData then
    characterId = levelData.CharacterID or 0
  end
  return {
    run_uid = runUid or 0,
    stage_id = stageId,
    round_id = roundIndex,
    card_character_id = characterId,
    result_info = result_info,
    card_info = card_info
  }
end

function SM_Balatro_ClientProto.ReportPlayEndSettlement(params)
  if not _SP.TrackSystem then
    return
  end
  if not params then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tonumber(params.run_uid) or 0
  event_data.card_character_id = tonumber(params.card_character_id)
  event_data.stage_id = tonumber(params.stage_id)
  event_data.round_id = tonumber(params.round_id)
  event_data.result_info = tostring(params.result_info)
  event_data.card_info = tostring(params.card_info)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Card_Play, config.SubCategoryType.Play_End_Settlement, event_data)
end

return SM_Balatro_ClientProto
