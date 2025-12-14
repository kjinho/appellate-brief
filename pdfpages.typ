// pdfpages.typ
// Copyright 2025, Jin-Ho King, except for pdf-number-pages, which has been adopted from another source
// cited below.
// Use of this code is governed by the License in the LICENSE.txt file.
// This file is named after the LaTeX package of the same name.

// TO USE:
// * Import the package:
//   #import "pdfpages.typ": *
// * Include an external PDF `memo-file.pdf`, nicknaming it "memo":
//   #insert-all-pages("memo", "memo-file.pdf")
// * Create a reference to a specific page of the included PDF:
//   #ref(<memo3>) // links to page 3 of the file nicknamed "memo"


// pdf-number-pages taken from: https://github.com/typst/typst/issues/6644#issuecomment-3180229872
#let pdf-number-pages(filename) = {
    let data = read(filename, encoding: none)
    let dict-start-pattern = bytes("<<")
    let type-pattern = bytes("/Type")
    let type-pages-pattern-one = bytes("/Type /Pages")
    let type-pages-pattern-two = bytes("/Type/Pages")
    let count-pattern = bytes("/Count")

    let last-dict-start-idx = 0
    let page-count = -1
    for idx in range(data.len()-50) {
        if data.at(idx) == 60 and data.slice(idx, count: dict-start-pattern.len()) == dict-start-pattern {
            last-dict-start-idx = idx
        } else if data.at(idx) == 47 and data.slice(idx, count: type-pattern.len()) == type-pattern {
            if data.slice(idx, count: type-pages-pattern-one.len()) == type-pages-pattern-one or data.slice(idx, count: type-pages-pattern-two.len()) == type-pages-pattern-two {
                // we are in the pdf object that defines the total page number
                for idx in range(last-dict-start-idx, data.len()-50) {
                    if data.at(idx) == 47 and data.slice(idx, count: count-pattern.len()) == count-pattern {
                        let idx-count-start = idx + count-pattern.len()
                        // now find the next "/" or ">"
                        for idx in range(idx-count-start, data.len()-50) {
                            if data.at(idx) == 47 or data.at(idx) == 62 {
                                page-count = int(str(data.slice(idx-count-start, idx)).trim())
                                break
                            }
                        }
                        break
                    }
                }
                break
              }
        }

    }
    page-count
}

#let insert-all-pages(nickname, filename) = {
  let page-count = pdf-number-pages(filename)
    //[#filename has #page-count pages.]
    [#grid(
      columns: 1,
      ..range(page-count).map(
        p => [#image(filename, page: p + 1) #label(nickname + str(p + 1))],
      ),
    )]
}

#set page(
  paper: "us-letter",
  numbering: "1",
  supplement: "Add."
)

#set ref(form: "page")
