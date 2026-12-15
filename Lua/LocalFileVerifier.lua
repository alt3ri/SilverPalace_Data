local Verifier = {}
local MAX_INTEGER = 9007199254740991

local function dense_array(value, label)
  assert(type(value) == "table" and #value >= 1 and #value <= 200, label .. " must contain 1..200 files")
  local count = 0
  for key in pairs(value) do
    assert(type(key) == "number" and key >= 1 and key <= #value and key == math.floor(key), label .. " must be an array")
    count = count + 1
  end
  assert(count == #value, label .. " must be dense")
  return value
end

local function safe_relative_path(value)
  assert(type(value) == "string" and "" ~= value and #value <= 4096, "missing local relative_path")
  assert(not value:find("[%z\001-\031\127\\:*?]") and value:sub(1, 1) ~= "/" and value:sub(-1) ~= "/" and not value:find("//", 1, true), "unsafe local relative_path")
  for segment in value:gmatch("[^/]+") do
    assert("." ~= segment and ".." ~= segment and not segment:match("[ .]$"), "unsafe local path segment")
  end
  return value
end

function Verifier.Capture(p4_files, local_files)
  local expected, remaining, local_paths = {}, {}, {}
  for _, file in ipairs(dense_array(p4_files, "p4_files")) do
    assert(type(file) == "table" and type(file.path) == "string" and file.path ~= "", "invalid P4 file binding")
    assert(type(file.revision) == "number" and file.revision > 0 and file.revision <= MAX_INTEGER and file.revision == math.floor(file.revision), "invalid P4 revision binding")
    assert(expected[file.path] == nil, "duplicate P4 file binding")
    expected[file.path], remaining[file.path] = file.revision, true
  end
  local result = {}
  for _, file in ipairs(dense_array(local_files, "local_files; regenerate context with prepare-context.ps1")) do
    assert(type(file) == "table" and type(file.path) == "string", "invalid local file binding")
    assert(remaining[file.path] and expected[file.path] == file.revision, "local file/revision does not match manifest: " .. file.path)
    local relative_path = safe_relative_path(file.relative_path)
    assert(not local_paths[relative_path:lower()], "duplicate local file path: " .. relative_path)
    assert("string" == type(file.md5) and 32 == #file.md5 and not file.md5:find("[^0-9a-f]"), "invalid full-file MD5: " .. relative_path)
    local_paths[relative_path:lower()] = true
    remaining[file.path] = nil
    result[#result + 1] = {
      path = file.path,
      revision = file.revision,
      relative_path = relative_path,
      md5 = file.md5
    }
  end
  assert(nil == next(remaining), "local verification metadata does not cover the complete P4 manifest")
  table.sort(result, function(a, b)
    return a.path < b.path
  end)
  return result
end

function Verifier.Check(p4_files, local_files, check_full_md5)
  assert(type(check_full_md5) == "function", "full-file MD5 checker is unavailable")
  local files = Verifier.Capture(p4_files, local_files)
  for _, file in ipairs(files) do
    local ok, matches = pcall(check_full_md5, file.relative_path, file.md5)
    if not ok or true ~= matches then
      error("Local file verification failed: " .. file.relative_path .. " (" .. file.path .. "#" .. tostring(file.revision) .. "): " .. (ok and "missing, unreadable or changed; prepare the matching test session again" or tostring(matches)), 0)
    end
  end
  return true
end

function Verifier.CopyBaseline(files)
  local result, seen = {}, {}
  for _, file in ipairs(dense_array(files, "battle baseline")) do
    assert(type(file) == "table", "invalid baseline file")
    local path = safe_relative_path(file.relative_path)
    assert(not seen[path:lower()], "duplicate baseline path")
    assert(type(file.md5) == "string" and 32 == #file.md5 and not file.md5:find("[^0-9a-f]"), "invalid baseline MD5: " .. path)
    seen[path:lower()] = true
    result[#result + 1] = {
      relative_path = path,
      md5 = file.md5
    }
  end
  table.sort(result, function(a, b)
    return a.relative_path:lower() < b.relative_path:lower()
  end)
  return result
end

function Verifier.CaptureBaseline(paths, calculate_md5)
  local files = {}
  for _, path in ipairs(dense_array(paths, "configured files")) do
    path = safe_relative_path(path)
    files[#files + 1] = {
      relative_path = path,
      md5 = calculate_md5(path)
    }
  end
  return Verifier.CopyBaseline(files)
end

function Verifier.CheckBaseline(files, check_full_md5)
  for _, file in ipairs(Verifier.CopyBaseline(files)) do
    local ok, matches = pcall(check_full_md5, file.relative_path, file.md5)
    assert(ok and true == matches, "battle baseline no longer matches: " .. file.relative_path)
  end
  return true
end

function Verifier.MatchBaseline(baseline, prepared_files)
  local before, after = Verifier.CopyBaseline(baseline), Verifier.CopyBaseline(prepared_files)
  assert(#before == #after, "prepared file set differs from battle baseline")
  for index, file in ipairs(before) do
    assert(file.relative_path:lower() == after[index].relative_path:lower() and file.md5 == after[index].md5, "prepared bytes differ from battle baseline: " .. file.relative_path)
  end
  return true
end

return Verifier
