///|
test "grouped CSV emits independent unit rows and reads back lexical values" {
  let message = attached_example()
  let text = message.encode_grouped_csv2()
  assert_true(text.contains(",I,A,,,kW"))
  assert_true(text.contains(",I,A,2026-01,1.0,"))
  let restored = decode_csv2(message.dataset().structure(), text)
  assert_eq(restored.dataset().observations(), message.dataset().observations())
}

///|
test "two measure-specific attributes share one partial key row and fit the row budget" {
  let base = attachment_fixture()
  let parts = base.components()
  parts.push(
    Component::new(
      "ENERGY_UNIT",
      Attribute(["AREA"]),
      Text,
      group=Some("AreaGroup"),
      measure_ids=["ENERGY"],
    ),
  )
  let structure = Structure::new(
    base.reference(),
    parts,
    groups=base.groups(),
    limits=Limits::new(max_rows=2),
  )
  let input =
    #|STRUCTURE,STRUCTURE_ID,ACTION,AREA,TIME_PERIOD,POWER,ENERGY,POWER_UNIT,QUALITY,ENERGY_UNIT
    #|datastructure,DEMO:ENERGY(1.0),I,A,,,,kW,,kWh
    #|datastructure,DEMO:ENERGY(1.0),I,A,2026-01,12.50,300.00,,P,
  let message = decode_csv2(structure, input)
  let encoded = message.encode_grouped_csv2()
  assert_true(encoded.contains(",I,A,,,,kW,,kWh"))
  let restored = decode_csv2(structure, encoded)
  assert_eq(restored.dataset().observations(), message.dataset().observations())
}
