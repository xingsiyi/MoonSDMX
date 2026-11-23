///|
/// Write one Information row per populated partial key, combining its attributes.
pub fn DataMessage::encode_grouped_csv2(
  self : DataMessage,
) -> String raise SdmxError {
  if !self.notes.is_empty() {
    raise Unsupported(feature="CSV cannot preserve annotation bindings")
  }
  let structure = self.dataset.structure
  if self.dataset.rows.is_empty() {
    return self.encode_csv2()
  }
  let prefix = [self.kind.format(), self.reference.format(), "I"]
  let header = ["STRUCTURE", "STRUCTURE_ID", "ACTION"]
  header.append(structure.components().map(c => c.id))
  let rows : Array[Array[String]] = [header]
  let attr_start = 3 +
    structure.dimensions.length() +
    structure.measures.length()
  let partial : Array[Bool] = []
  let groups : Map[String, Array[String]] = Map([])
  for i, component in structure.attributes {
    let positions = attachment_positions(structure, component)
    let scoped = positions.length() < structure.dimensions.length()
    partial.push(scoped)
    if scoped {
      for item in self.dataset.attached_values(component.id) {
        let key = Array::make(structure.dimensions.length(), "")
        for (dimension, value) in item.key {
          key[structure.positions[dimension]] = value
        }
        let token = framed_key(key)
        let row = match groups.get(token) {
          Some(row) => row
          None => {
            if rows.length() - 1 >= structure.limits.max_rows {
              raise Limit(
                resource="CSV rows",
                maximum=structure.limits.max_rows,
              )
            }
            let row = prefix.copy()
            row.append(key)
            row.append(Array::make(header.length() - row.length(), ""))
            groups[token] = row
            rows.push(row)
            row
          }
        }
        row[attr_start + i] = item.value
      }
    }
  }
  for observation in self.dataset.rows {
    if rows.length() - 1 >= structure.limits.max_rows {
      raise Limit(resource="CSV rows", maximum=structure.limits.max_rows)
    }
    let row = prefix.copy()
    row.append(observation.key)
    row.append(observation.measures.map(value => value.unwrap_or("")))
    for i, value in observation.attributes {
      row.push(if partial[i] { "" } else { value.unwrap_or("") })
    }
    rows.push(row)
  }
  csv_document(rows, structure.limits)
}
