-- A third-party panel can store metadata or use nonconsecutive keys. Only
-- plain, dense arrays are safe to filter and renumber.
function BridgeSpan_IsUIList(items)
    if type(items) ~= "table" or getmetatable(items) then return false; end
    local size = #items;
    local count = 0;
    for key in pairs(items) do
        if type(key) ~= "number" or key < 1 or key > size or key % 1 ~= 0 then return false; end
        count = count + 1;
    end
    return count == size;
end
