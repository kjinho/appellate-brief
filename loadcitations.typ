// loadcitations.typ
// Copyright 2025, Jin-Ho King
// Use of this code is governed by the License in the LICENSE.txt file.

// To use:
//   Create a CSV of the citations, with columns in the following order:
//     Category,Short,Full
//   Category refers to the grouping category (e.g., "Cases", "Statutes").
//   Short refers to the nickname to use with #cite (defined below)
//   Full refers to the full citation that appears in the table of authorities
// In the typst file:
//   #import "in-dexter-toa.typ": *
//   #import "loadcitations.typ": *
//   #let citations = load_citations("CitationTest-Sheet2.csv")
//   #let cite(name) = {
//     let (category, fullcite) = citations.at(name)
//     index(fullcite, initial: category)
//   }
//   // To generate the table of authorities:
//   #make-index(title: none)
//   // To flag a citation, use #cite (defined above):
//   _See_ #cite("marbury") _Marbury v. Madison_, 5 U.S. 137, 139 (1803).


#let load_citations(file) = {
  let data = csv(file)
  let parsed = (:)
  for (category, short, full) in data {
    parsed.insert(short, (category, full))
  }
  parsed
}
