//
//  RowDeletionTests.swift
//  SequelBridgeTests
//
//  Deleting rows from the Content tab's grid. Only the − under the grid did it: ⌫ did
//  nothing and the right-click menu had no Delete, so a tester asked whether rows could
//  be deleted at all. The keys and the menu item both lead to the same question as −.
//

import AppKit
import Testing
@testable import SequelBridge

@Suite("Deleting rows from the grid: which keys, and what the menu item says")
struct RowDeletionTests {

    @Test("⌫ and ⌦ delete, alone or with ⌘ as in Finder; with another modifier, or another key, they don't")
    func keys() {
        #expect(RowDeletion.isDeleteKey(keyCode: 51, modifiers: []))                    // ⌫
        #expect(RowDeletion.isDeleteKey(keyCode: 117, modifiers: .function))            // ⌦ reports fn
        #expect(RowDeletion.isDeleteKey(keyCode: 51, modifiers: .command))              // ⌘⌫
        #expect(RowDeletion.isDeleteKey(keyCode: 51, modifiers: .capsLock))
        #expect(!RowDeletion.isDeleteKey(keyCode: 51, modifiers: .option))
        #expect(!RowDeletion.isDeleteKey(keyCode: 51, modifiers: .shift))
        #expect(!RowDeletion.isDeleteKey(keyCode: 51, modifiers: .control))
        #expect(!RowDeletion.isDeleteKey(keyCode: 51, modifiers: [.command, .shift]))
        #expect(!RowDeletion.isDeleteKey(keyCode: 0, modifiers: []))                    // a
        #expect(!RowDeletion.isDeleteKey(keyCode: 36, modifiers: []))                   // Return
    }

    @Test("the menu item and the question's button name the rows the same way")
    func titles() {
        #expect(RowDeletion.title(count: 1) == "Delete Row")
        #expect(RowDeletion.title(count: 3) == "Delete 3 Rows")
    }
}
