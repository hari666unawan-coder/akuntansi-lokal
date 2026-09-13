import { Injectable, OnModuleInit, OnModuleDestroy } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';

/**
 * Prisma Service - Singleton untuk database access
 * 
 * Menggunakan PrismaClient dengan konfigurasi:
 * - Log query untuk development
 * - Timeout untuk long-running queries
 */
@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit, OnModuleDestroy {
  async onModuleInit() {
    await this.$connect();
  }

  async onModuleDestroy() {
    await this.$disconnect();
  }

  /**
   * Enable query logging untuk development
   */
  enableQueryLogging() {
    this.$use(async (params, next) => {
      const before = Date.now();
      const result = await next(params);
      const after = Date.now();
      
      console.log(
        `Query ${params.model}.${params.action} took ${after - before}ms`,
      );
      
      return result;
    });
  }

  /**
   * Bersihkan database untuk testing
   * HANYA untuk environment test!
   */
  async cleanDatabase() {
    // Urutan penting karena foreign key constraints
    await this.paymentAllocation.deleteMany();
    await this.journalLine.deleteMany();
    await this.journalEntry.deleteMany();
    await this.invoiceLine.deleteMany();
    await this.invoice.deleteMany();
    await this.billLine.deleteMany();
    await this.bill.deleteMany();
    await this.payment.deleteMany();
    await this.expense.deleteMany();
    await this.account.deleteMany();
    await this.customer.deleteMany();
    await this.vendor.deleteMany();
    await this.product.deleteMany();
    await this.taxRate.deleteMany();
    await this.accountingPeriod.deleteMany();
    await this.documentSequence.deleteMany();
    await this.user.deleteMany();
    await this.company.deleteMany();
  }
}
