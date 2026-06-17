// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BookMarketplace {

    struct Book {
        string title;
        uint256 price;
        bool sold;
        address owner;
    }

    mapping(uint256 => Book) public bookList;

    uint256 public totalBooks;

    event BookAdded(
        uint256 bookId,
        string title,
        uint256 price,
        address owner
    );

    event BookPurchased(
        uint256 bookId,
        address buyer,
        uint256 amountPaid
    );

    function addBook(
        string memory _title,
        uint256 _price
    ) public {

        bookList[totalBooks] = Book(
            _title,
            _price,
            false,
            msg.sender
        );

        emit BookAdded(
            totalBooks,
            _title,
            _price,
            msg.sender
        );

        totalBooks++;
    }

    function getBook(
        uint256 _bookId
    )
        public
        view
        returns(
            string memory,
            uint256,
            bool,
            address
        )
    {
        Book memory b = bookList[_bookId];

        return (
            b.title,
            b.price,
            b.sold,
            b.owner
        );
    }

    function buyBook(
        uint256 _bookId
    )
        public
        payable
    {
        Book storage b = bookList[_bookId];

        require(
            !b.sold,
            "Book already sold"
        );

        require(
            msg.value >= b.price,
            "Not enough payment"
        );

        address oldOwner = b.owner;

        b.owner = msg.sender;
        b.sold = true;

        payable(oldOwner).transfer(
            b.price
        );

        if(msg.value > b.price)
        {
            uint256 refund =
                msg.value - b.price;

            payable(msg.sender)
                .transfer(refund);
        }

        emit BookPurchased(
            _bookId,
            msg.sender,
            msg.value
        );
    }

    function checkSoldStatus(
        uint256 _bookId
    )
        public
        view
        returns(bool)
    {
        return bookList[_bookId].sold;
    }

    function getOwnerAddress(
        uint256 _bookId
    )
        public
        view
        returns(address)
    {
        return bookList[_bookId].owner;
    }

    function getTotalBooks()
        public
        view
        returns(uint256)
    {
        return totalBooks;
    }
}